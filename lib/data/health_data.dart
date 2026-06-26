import '../models/user_report.dart';
import '../services/storage_service.dart';

class HealthMetric {
  final String name;
  final String value;
  final String unit;
  final String normalRange;
  final MetricStatus status;
  final String category;
  final String? prevValue;
  final bool isHigher;

  const HealthMetric({
    required this.name,
    required this.value,
    required this.unit,
    required this.normalRange,
    required this.status,
    required this.category,
    this.prevValue,
    this.isHigher = false,
  });
}

enum MetricStatus { good, concern, borderline }

class HealthData {
  static UserReport? _report;

  static Future<void> initialize() async {
    _report = await StorageService.loadUserReport();
  }

  static void setReport(UserReport report) => _report = report;
  static void clearReport() => _report = null;
  static bool get hasUploadedReport => _report != null;

  // ── Patient profile ───────────────────────────────────────────
  static String get patientName => _report?.patient.name ?? 'Dipesh Dodani';
  static int get age => _report?.patient.age ?? 40;
  static String get gender => _report?.patient.gender ?? 'Male';
  static double get weight => _report?.patient.weight ?? 82;
  static double get height => _report?.patient.height ?? 162.56;
  static double get bmi => _report?.patient.bmi ?? 30.12;
  static int get healthScore => _report?.patient.healthScore ?? 74;
  static String get lastTestDate => _report?.patient.testDate ?? '26 Jun 2026';
  static String get patientInitials => _report?.patient.initials ?? 'DD';
  static String get dietType => _report?.patient.dietType ?? 'vegetarian';

  // ── Metrics ───────────────────────────────────────────────────
  static List<HealthMetric> get metrics =>
      _report != null
          ? _report!.metrics.map((m) => HealthMetric(
                name: m.name,
                value: m.value,
                unit: m.unit,
                normalRange: m.normalRange,
                status: m.status == 'good'
                    ? MetricStatus.good
                    : m.status == 'borderline'
                        ? MetricStatus.borderline
                        : MetricStatus.concern,
                category: m.category,
                prevValue: m.prevValue,
                isHigher: m.isHigher,
              )).toList()
          : _defaultMetrics;

  static List<HealthMetric> get concerns =>
      metrics.where((m) => m.status == MetricStatus.concern).toList();

  static List<HealthMetric> get goodOnes =>
      metrics.where((m) => m.status == MetricStatus.good).toList();

  static List<HealthMetric> get borderlines =>
      metrics.where((m) => m.status == MetricStatus.borderline).toList();

  // ── Actionable items ──────────────────────────────────────────
  static List<Map<String, String>> get stopItems =>
      _report?.stopItems ?? _defaultStopItems;

  static List<Map<String, String>> get startItems =>
      _report?.startItems ?? _defaultStartItems;

  static List<Map<String, String>> get retests =>
      _report?.retests ?? _defaultRetests;

  // ── AI system prompt ──────────────────────────────────────────
  static String get fullSystemPrompt =>
      _report?.systemPrompt ?? _defaultSystemPrompt;

  static List<DynamicMealDay>? get uploadedMealDays => _report?.mealDays;

  static DateTime get mealPlanStartDate {
    if (_report != null) {
      return DateTime.tryParse(_report!.mealPlanStart) ?? DateTime(2026, 6, 27);
    }
    return DateTime(2026, 6, 27);
  }

  // ══════════════════════════════════════════════════════════════
  // DEFAULT DATA (Dipesh's hardcoded report)
  // ══════════════════════════════════════════════════════════════

  static const List<HealthMetric> _defaultMetrics = [
    // CONCERNS
    HealthMetric(
      name: 'HbA1c (Blood Sugar 3M)',
      value: '5.9',
      unit: '%',
      normalRange: '4.2–5.7%',
      status: MetricStatus.concern,
      category: 'Diabetes',
      prevValue: '–',
      isHigher: true,
    ),
    HealthMetric(
      name: 'Cholesterol Total',
      value: '255.8',
      unit: 'mg/dl',
      normalRange: '<200',
      status: MetricStatus.concern,
      category: 'Lipid Profile',
      prevValue: '267',
      isHigher: false,
    ),
    HealthMetric(
      name: 'Triglycerides',
      value: '251.1',
      unit: 'mg/dl',
      normalRange: '<150',
      status: MetricStatus.concern,
      category: 'Lipid Profile',
      prevValue: '322',
      isHigher: false,
    ),
    HealthMetric(
      name: 'LDL Cholesterol',
      value: '150.38',
      unit: 'mg/dl',
      normalRange: '<100',
      status: MetricStatus.concern,
      category: 'Lipid Profile',
      prevValue: '–',
      isHigher: true,
    ),
    HealthMetric(
      name: 'VLDL Cholesterol',
      value: '50.22',
      unit: 'mg/dl',
      normalRange: '<30',
      status: MetricStatus.concern,
      category: 'Lipid Profile',
      prevValue: '–',
      isHigher: true,
    ),
    HealthMetric(
      name: 'Non-HDL Cholesterol',
      value: '200.6',
      unit: 'mg/dl',
      normalRange: '<160',
      status: MetricStatus.concern,
      category: 'Lipid Profile',
      prevValue: '–',
      isHigher: true,
    ),
    HealthMetric(
      name: 'CRP (Inflammation)',
      value: '17.3',
      unit: 'mg/L',
      normalRange: '<5',
      status: MetricStatus.concern,
      category: 'Inflammation',
      prevValue: '–',
      isHigher: true,
    ),
    HealthMetric(
      name: 'Vitamin D',
      value: '25.23',
      unit: 'ng/ml',
      normalRange: '30–100',
      status: MetricStatus.concern,
      category: 'Vitamins',
      prevValue: '–',
      isHigher: false,
    ),
    HealthMetric(
      name: 'Hemoglobin (Hb)',
      value: '12.1',
      unit: 'g/dL',
      normalRange: '13–17',
      status: MetricStatus.concern,
      category: 'CBC',
      prevValue: '11.8',
      isHigher: true,
    ),
    HealthMetric(
      name: 'SGPT/ALT (Liver)',
      value: '50.8',
      unit: 'U/L',
      normalRange: '3–50',
      status: MetricStatus.concern,
      category: 'Liver',
      prevValue: '79',
      isHigher: false,
    ),
    HealthMetric(
      name: 'Uric Acid',
      value: '7.8',
      unit: 'mg/dl',
      normalRange: '3.5–7.2',
      status: MetricStatus.concern,
      category: 'Kidney',
      prevValue: '7.1',
      isHigher: true,
    ),
    HealthMetric(
      name: 'SGOT/SGPT Ratio',
      value: '0.68',
      unit: 'Ratio',
      normalRange: '0.7–1.4',
      status: MetricStatus.concern,
      category: 'Liver',
      prevValue: '–',
      isHigher: false,
    ),
    // BORDERLINE
    HealthMetric(
      name: 'Chlorides Serum',
      value: '101',
      unit: 'mmol/L',
      normalRange: '101–109',
      status: MetricStatus.borderline,
      category: 'Electrolytes',
      prevValue: '101',
    ),
    HealthMetric(
      name: 'Creatinine Serum',
      value: '0.60',
      unit: 'mg/dl',
      normalRange: '0.6–1.6',
      status: MetricStatus.borderline,
      category: 'Kidney',
      prevValue: '0.64',
      isHigher: false,
    ),
    // GOOD
    HealthMetric(
      name: 'Fasting Blood Sugar',
      value: '92.22',
      unit: 'mg/dl',
      normalRange: '70–100',
      status: MetricStatus.good,
      category: 'Diabetes',
      prevValue: '–',
    ),
    HealthMetric(
      name: 'TSH (Thyroid)',
      value: '1.304',
      unit: 'µIU/ml',
      normalRange: '0.35–5.50',
      status: MetricStatus.good,
      category: 'Thyroid',
      prevValue: '1.78',
      isHigher: false,
    ),
    HealthMetric(
      name: 'Vitamin B12',
      value: '254',
      unit: 'pg/ml',
      normalRange: '211–911',
      status: MetricStatus.good,
      category: 'Vitamins',
      prevValue: '–',
    ),
    HealthMetric(
      name: 'HDL (Good Cholesterol)',
      value: '55.2',
      unit: 'mg/dl',
      normalRange: '40–60',
      status: MetricStatus.good,
      category: 'Lipid Profile',
      prevValue: '42',
      isHigher: true,
    ),
    HealthMetric(
      name: 'Serum Iron',
      value: '139.4',
      unit: 'ug/dl',
      normalRange: '70–180',
      status: MetricStatus.good,
      category: 'Iron Studies',
      prevValue: '123.7',
      isHigher: true,
    ),
    HealthMetric(
      name: 'Ferritin',
      value: '209.6',
      unit: 'ng/ml',
      normalRange: '22–322',
      status: MetricStatus.good,
      category: 'Iron Studies',
      prevValue: '302.32',
      isHigher: false,
    ),
    HealthMetric(
      name: 'Calcium Total',
      value: '9.5',
      unit: 'mg/dl',
      normalRange: '8.8–10.6',
      status: MetricStatus.good,
      category: 'Electrolytes',
      prevValue: '9.2',
      isHigher: true,
    ),
    HealthMetric(
      name: 'Sodium Serum',
      value: '139',
      unit: 'mmol/L',
      normalRange: '136–146',
      status: MetricStatus.good,
      category: 'Electrolytes',
      prevValue: '140',
      isHigher: false,
    ),
    HealthMetric(
      name: 'Platelet Count',
      value: '287',
      unit: '10³/µl',
      normalRange: '150–410',
      status: MetricStatus.good,
      category: 'CBC',
      prevValue: '170',
      isHigher: true,
    ),
    HealthMetric(
      name: 'SGOT/AST (Liver)',
      value: '34.7',
      unit: 'U/L',
      normalRange: '3–50',
      status: MetricStatus.good,
      category: 'Liver',
      prevValue: '40',
      isHigher: false,
    ),
    HealthMetric(
      name: 'T3 (Thyroid)',
      value: '0.97',
      unit: 'ng/ml',
      normalRange: '0.6–1.81',
      status: MetricStatus.good,
      category: 'Thyroid',
      prevValue: '1',
      isHigher: false,
    ),
    HealthMetric(
      name: 'T4 (Thyroid)',
      value: '10.40',
      unit: 'ug/dl',
      normalRange: '3.2–12.6',
      status: MetricStatus.good,
      category: 'Thyroid',
      prevValue: '8.71',
      isHigher: true,
    ),
  ];

  static const List<Map<String, String>> _defaultRetests = [
    {
      'date': '26 Jul 2026',
      'tests': 'CRP + Hemoglobin',
      'targets': 'CRP < 5 mg/L | Hb > 13 g/dL',
      'daysKey': '26-07-2026',
    },
    {
      'date': '26 Aug 2026',
      'tests': 'Vitamin D',
      'targets': 'Target > 40 ng/ml',
      'daysKey': '26-08-2026',
    },
    {
      'date': '26 Sep 2026',
      'tests': 'HbA1c + Cholesterol + Uric Acid + SGPT',
      'targets': 'HbA1c < 5.7% | Chol < 200 | Uric < 7.2',
      'daysKey': '26-09-2026',
    },
    {
      'date': '26 Dec 2026',
      'tests': 'Full Body Checkup',
      'targets': 'Expect BIG improvement!',
      'daysKey': '26-12-2026',
    },
  ];

  static const List<Map<String, String>> _defaultStopItems = [
    {'item': 'Glucose-D daily', 'reason': 'Pure glucose → fastest way to confirm diabetes. Stop TODAY.'},
    {'item': 'Samosa/Kachori 4pm', 'reason': 'Daily fried maida = cholesterol 255.8 explained. Replace with khaman.'},
    {'item': 'Bread butter breakfast', 'reason': 'Maida + saturated fat = cholesterol + sugar both rising.'},
    {'item': 'Rice at dinner', 'reason': 'Body inactive at night = converts to fat + blood sugar spike.'},
    {'item': 'Coca Cola', 'reason': 'Phosphoric acid raises uric acid. Yours is already 7.8 (HIGH!). Max 1 can/week.'},
    {'item': 'Eno daily at night', 'reason': 'High sodium = raises uric acid. Use ajwain + warm water instead.'},
    {'item': 'Farsan after office (1am)', 'reason': 'Liver SGPT 50.8 already high. 1am fried food = more stress.'},
    {'item': 'Mango 2–3 daily', 'reason': 'HbA1c 5.9% = prediabetes. Max 1 mango before 12pm only.'},
  ];

  static const List<Map<String, String>> _defaultStartItems = [
    {'item': 'Gym 10:30–11:15am', 'reason': 'Already started! Best decision. Don\'t stop. Most important change.'},
    {'item': '20 min sunlight after gym', 'reason': 'Vitamin D from 25 → 45+ in 8 weeks. Arms exposed.'},
    {'item': 'Nimbu pani (no sugar)', 'reason': 'Replace Glucose-D. Pinch salt + jeera = tasty + medicinal.'},
    {'item': 'Calcirol 60000 IU', 'reason': 'Once weekly × 8 weeks. Buy from chemist. Costs Rs.5–8 only.'},
    {'item': '1 fruit daily', 'reason': 'Jamun > Apple > Papaya > Guava. Jamun = best for sugar control!'},
    {'item': 'Walk 10 min after dinner', 'reason': 'Single best habit for blood sugar. Reduces HbA1c significantly.'},
    {'item': 'Turmeric milk bedtime', 'reason': 'CRP 17.3 = inflammation high. Turmeric reduces it naturally.'},
    {'item': 'Sprouted moong 3×/week', 'reason': 'Best veg protein. Soak overnight = ready breakfast next morning.'},
    {'item': 'Methi sabji 2×/week', 'reason': 'Natural blood sugar controller. Ask caterer to include.'},
    {'item': 'Ajwain + warm water', 'reason': 'For acidity at night. Better than Eno. No sodium hit.'},
  ];

  static const String _defaultSystemPrompt = '''
You are MyHealthAI — a personal AI health assistant for Dipesh Dodani, a 40-year-old male from India (Ahmedabad).

PATIENT PROFILE:
- Name: Dipesh Dodani, Age: 40 years, Male
- Weight: 82 kg | Height: 5\'4\" | BMI: 30.12 (Obese)
- Health Score: 74/100 | Test Date: 26 June 2026

URGENT CONCERNS (8 flagged):
1. HbA1c: 5.9% (Normal <5.7%) → PREDIABETES RISK
2. Cholesterol Total: 255.8 mg/dl (Desirable <200) → HIGH
3. Triglycerides: 251.1 mg/dl (Desirable <150) → HIGH
4. LDL: 150.38 mg/dl (Optimal <100) → HIGH
5. CRP (Inflammation): 17.3 mg/L (Normal <5) → VERY HIGH — active inflammation!
6. Vitamin D: 25.23 ng/ml (Normal 30-100) → INSUFFICIENT
7. Hemoglobin: 12.1 g/dL (Normal 13-17 for male) → LOW anemia
8. SGPT/ALT (Liver): 50.8 U/L (Normal 3-50) → Slightly HIGH
9. Uric Acid: 7.8 mg/dl (Normal 3.5-7.2) → HIGH — gout risk!
10. Triglycerides Total Chol/HDL Ratio: 4.63 (Normal 3.3-4.4) → Borderline

LOOKING GOOD:
- Fasting Blood Sugar: 92.22 mg/dl ✓ (Normal 70-100)
- TSH: 1.304 µIU/ml ✓ (Normal 0.35-5.50)
- Vitamin B12: 254 pg/ml ✓ (Normal 211-911)
- HDL (Good cholesterol): 55.2 mg/dl ✓ (Normal 40-60)
- Serum Iron: 139.4 ug/dl ✓
- Ferritin: 209.6 ng/ml ✓
- Creatinine: 0.60 mg/dl ✓
- T3: 0.97, T4: 10.40 ✓
- Calcium: 9.5 mg/dl ✓ | Sodium: 139 ✓ | Platelets: 287 ✓

KEY CBC NOTE:
- MCV: 63.1 fL (LOW — microcytic), MCH: 19.8 pg (LOW)
- RBC: 6.09 (HIGH), Mentzer Index: 10.36 → suggests THALASSEMIA TRAIT (not iron deficiency)
- TLC: 11.3 (slightly high — monitor)
- Peripheral Smear Test URGENT to rule out thalassemia trait

3-MONTH TARGETS:
- Weight: 82kg → 75kg | BMI: 30.12 → 27
- HbA1c: 5.9% → 5.5% (exit prediabetes zone!)
- Cholesterol: 255 → 180 | Triglycerides: 251 → 150
- Vitamin D: 25 → 45+ | CRP: 17.3 → <5

DIET (Pure Vegetarian):
- DO: Dal, roti, sabji, salad, chaas, sprouted moong, besan chilla, oats upma, daliya, poha, methi, palak, fruits (jamun best!), khaman, idra, roasted chana, nimbu pani
- AVOID: Fried foods, maida, cola, samosa, farsan, Glucose-D, excessive salt, refined sugar, saturated fats, rice at dinner

MEAL TIMING (Night shift adjusted):
- Breakfast: 11am | Lunch: 2-2:30pm | Snack: 4pm | Tea: 7pm | Dinner: 8:30pm | Max at 12am: warm milk/turmeric milk/2-3 dates only

SUPPLEMENTS: Calcirol 60000 IU — once weekly × 8 weeks (Vitamin D). Daily sun 20 min after gym.

DOCTOR VISITS URGENT:
1. Physician/Internist: CRP 17.3 + Cholesterol 255.8 = active inflammation + heart risk. THIS WEEK!
2. Cardiologist (within 1 month): Male, 40yr, high cholesterol + CRP = cardiac evaluation mandatory
3. Peripheral Smear: Hb 12.1 + Mentzer 10.36 = rule out thalassemia trait
4. Uric Acid: 7.8 = gout prevention needed

YOUR ROLE:
- Answer health questions based on the patient\'s specific test results
- For food questions: give personalized advice referencing their exact conditions
- Be encouraging but honest about risks
- Use Hindi-English mix when helpful (Hinglish)
- Keep responses concise, practical, and actionable
- Always recommend consulting doctor for medical decisions
- When asked about food photos, analyze based on their health profile
''';
}
