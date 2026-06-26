import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:pdfx/pdfx.dart';
import '../models/user_report.dart';

class ReportService {
  static const _openAiBase = 'https://api.openai.com/v1';

  static Future<UserReport> analyzePdf(
    String filePath,
    String openAiKey, {
    void Function(String step)? onProgress,
  }) async {
    onProgress?.call('Reading PDF pages...');
    final imageBase64List = await _renderPdfToImages(filePath);

    if (imageBase64List.isEmpty) {
      throw Exception('Could not read PDF. Please ensure it is a valid health report PDF.');
    }

    onProgress?.call('Analyzing health metrics with AI...');
    final metricsJson = await _callVision(
      openAiKey: openAiKey,
      images: imageBase64List,
      prompt: _metricsPrompt,
    );

    onProgress?.call('Generating personalized meal plan...');
    final mealJson = await _callVision(
      openAiKey: openAiKey,
      images: imageBase64List,
      prompt: _mealPlanPrompt(metricsJson),
    );

    onProgress?.call('Saving report...');
    return _buildReport(metricsJson, mealJson);
  }

  static Future<List<String>> _renderPdfToImages(String filePath) async {
    final images = <String>[];
    PdfDocument? document;
    try {
      document = await PdfDocument.openFile(filePath);
      final totalPages = document.pagesCount;
      final pagesToRender = min(totalPages, 10);

      for (int i = 1; i <= pagesToRender; i++) {
        final page = await document.getPage(i);
        final pageImage = await page.render(
          width: page.width * 1.5,
          height: page.height * 1.5,
          format: PdfPageImageFormat.jpeg,
          quality: 85,
          backgroundColor: '#FFFFFF',
        );
        if (pageImage != null) {
          images.add(base64Encode(pageImage.bytes));
        }
        await page.close();
      }
    } finally {
      await document?.close();
    }
    return images;
  }

  static Future<String> _callVision({
    required String openAiKey,
    required List<String> images,
    required String prompt,
  }) async {
    final content = <Map<String, dynamic>>[
      {'type': 'text', 'text': prompt},
    ];

    for (final img in images) {
      content.add({
        'type': 'image_url',
        'image_url': {'url': 'data:image/jpeg;base64,$img', 'detail': 'high'},
      });
    }

    final response = await http.post(
      Uri.parse('$_openAiBase/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $openAiKey',
      },
      body: jsonEncode({
        'model': 'gpt-4o',
        'messages': [
          {
            'role': 'system',
            'content':
                'You are a medical AI that analyzes health reports. Always respond with valid JSON only, no markdown code blocks.',
          },
          {'role': 'user', 'content': content},
        ],
        'max_tokens': 4000,
        'response_format': {'type': 'json_object'},
      }),
    );

    if (response.statusCode != 200) {
      final err = jsonDecode(response.body);
      throw Exception(err['error']?['message'] ?? 'OpenAI API error ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['choices'] as List).first['message']['content'] as String;
  }

  static UserReport _buildReport(String metricsJson, String mealJson) {
    final m = jsonDecode(metricsJson) as Map<String, dynamic>;
    final ml = jsonDecode(mealJson) as Map<String, dynamic>;

    final patient = UserPatient.fromJson(
        (m['patient'] as Map<String, dynamic>?) ?? {});

    final metrics = (m['metrics'] as List<dynamic>? ?? [])
        .map((x) => DynamicMetric.fromJson(x as Map<String, dynamic>))
        .toList();

    final stopItems = (m['stopItems'] as List<dynamic>? ?? [])
        .map((x) => Map<String, String>.from(x as Map))
        .toList();

    final startItems = (m['startItems'] as List<dynamic>? ?? [])
        .map((x) => Map<String, String>.from(x as Map))
        .toList();

    final retests = (m['retests'] as List<dynamic>? ?? [])
        .map((x) => Map<String, String>.from(x as Map))
        .toList();

    final mealDays = (ml['days'] as List<dynamic>? ?? [])
        .map((x) => DynamicMealDay.fromJson(x as Map<String, dynamic>))
        .toList();

    final systemPrompt = _buildSystemPrompt(patient, metrics, stopItems, startItems);
    final mealStart = DateTime.now().toIso8601String();

    return UserReport(
      patient: patient,
      metrics: metrics,
      mealDays: mealDays,
      systemPrompt: systemPrompt,
      stopItems: stopItems,
      startItems: startItems,
      retests: retests,
      analyzedAt: DateTime.now(),
      mealPlanStart: mealStart,
    );
  }

  static String _buildSystemPrompt(
    UserPatient patient,
    List<DynamicMetric> metrics,
    List<Map<String, String>> stopItems,
    List<Map<String, String>> startItems,
  ) {
    final concerns = metrics
        .where((m) => m.status == 'concern')
        .map((m) => '- ${m.name}: ${m.value} ${m.unit} (Normal: ${m.normalRange}) → HIGH CONCERN')
        .join('\n');

    final good = metrics
        .where((m) => m.status == 'good')
        .map((m) => '- ${m.name}: ${m.value} ${m.unit} ✓')
        .join('\n');

    final stops = stopItems
        .map((s) => '- ${s['item']}: ${s['reason']}')
        .join('\n');

    final starts = startItems
        .map((s) => '- ${s['item']}: ${s['reason']}')
        .join('\n');

    return '''
You are MyHealthAI — a personal AI health assistant for ${patient.name}, a ${patient.age}-year-old ${patient.gender}.

PATIENT PROFILE:
- Name: ${patient.name} | Age: ${patient.age} years | ${patient.gender}
- Weight: ${patient.weight} kg | Height: ${patient.height} cm | BMI: ${patient.bmi}
- Health Score: ${patient.healthScore}/100 | Test Date: ${patient.testDate}
- Diet: ${patient.dietType}

CONCERNS:
$concerns

LOOKING GOOD:
$good

WHAT TO STOP:
$stops

WHAT TO START:
$starts

YOUR ROLE:
- Answer the patient's health questions based on THEIR specific test results
- For food questions: give personalized advice referencing their exact conditions
- Be encouraging but honest about risks
- Keep responses concise, practical, and actionable
- Always recommend consulting a doctor for medical decisions
- When asked about food photos, analyze based on their health profile
''';
  }

  static const String _metricsPrompt = '''
Analyze this health report and extract ALL information. Return a JSON object with this EXACT structure:

{
  "patient": {
    "name": "Full Name",
    "age": 35,
    "gender": "Male or Female",
    "weight": 70.0,
    "height": 170.0,
    "bmi": 24.2,
    "healthScore": 72,
    "testDate": "15 Jun 2026",
    "initials": "AB",
    "dietType": "vegetarian or non-vegetarian or vegan"
  },
  "metrics": [
    {
      "name": "Test Name",
      "value": "123.4",
      "unit": "mg/dl",
      "normalRange": "70-100",
      "status": "good or borderline or concern",
      "category": "Diabetes or Lipid Profile or Thyroid or Liver or Kidney or CBC or Vitamins or Electrolytes or Iron Studies or Inflammation or General",
      "prevValue": "120" or null,
      "isHigher": true or false
    }
  ],
  "stopItems": [
    {"item": "food or habit name", "reason": "why to stop based on their specific results"}
  ],
  "startItems": [
    {"item": "food or habit or supplement", "reason": "why to start based on their specific results"}
  ],
  "retests": [
    {
      "date": "26 Sep 2026",
      "tests": "test names to recheck",
      "targets": "target values",
      "daysKey": "26-09-2026"
    }
  ]
}

Rules:
- Extract EVERY blood test parameter found in the report
- status="concern" if outside normal range and clinically significant
- status="borderline" if at the edge of normal range
- status="good" if within normal range
- isHigher=true if the value is above the upper limit, false if below
- healthScore: calculate 0-100 based on overall results (more concerns = lower score)
- Generate 5-8 stopItems and 8-10 startItems specific to this patient's results
- Generate 3-4 retest dates (1 month, 2 months, 3 months, 6 months from test date)
- dietType: infer from report or patient profile if mentioned, default "vegetarian" for Indian patients
- If weight/height/BMI not in report, estimate from age/gender or use 0
''';

  static String _mealPlanPrompt(String metricsContext) => '''
Based on this patient's health analysis: $metricsContext

Generate a 30-day personalized meal plan starting from today. Return JSON with this EXACT structure:

{
  "days": [
    {
      "day": 1,
      "date": "27 Jun",
      "dayName": "Saturday",
      "dayType": "weekday or saturday or sunday",
      "breakfast": "specific meal",
      "lunch": "specific meal",
      "eveningSnack": "specific snack",
      "tea": "tea or beverage",
      "dinner": "specific meal",
      "lateNight": "light option or nothing",
      "avoid": "specific thing to avoid today",
      "tip": "motivational health tip referencing their specific test result"
    }
  ]
}

Rules:
- Generate all 30 days starting from today (${DateTime.now().day} ${_monthName(DateTime.now().month)} ${DateTime.now().year})
- dayType: "sunday"=cheat day, "saturday"=semi-relaxed, "weekday"=strict healthy
- Meals must address the patient's specific health concerns (high cholesterol → avoid fried, high sugar → limit sweets, etc.)
- Respect diet type from analysis (vegetarian/non-vegetarian)
- Sunday = 1 cheat meal allowed but dinner still healthy
- Tips should reference specific test values from their report to make it personal
- Meals should be practical, realistic, locally available foods
- Progress tips: build in encouragement as days go by
''';

  static String _monthName(int month) {
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month];
  }
}
