// Pure data models — no imports from health_data or meal_plan_data to avoid circular deps.
class UserPatient {
  final String name;
  final int age;
  final String gender;
  final double weight;
  final double height;
  final double bmi;
  final int healthScore;
  final String testDate;
  final String initials;
  final String dietType;

  const UserPatient({
    required this.name,
    required this.age,
    required this.gender,
    required this.weight,
    required this.height,
    required this.bmi,
    required this.healthScore,
    required this.testDate,
    required this.initials,
    required this.dietType,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'age': age,
        'gender': gender,
        'weight': weight,
        'height': height,
        'bmi': bmi,
        'healthScore': healthScore,
        'testDate': testDate,
        'initials': initials,
        'dietType': dietType,
      };

  factory UserPatient.fromJson(Map<String, dynamic> json) => UserPatient(
        name: json['name']?.toString() ?? '',
        age: (json['age'] as num?)?.toInt() ?? 0,
        gender: json['gender']?.toString() ?? '',
        weight: (json['weight'] as num?)?.toDouble() ?? 0,
        height: (json['height'] as num?)?.toDouble() ?? 0,
        bmi: (json['bmi'] as num?)?.toDouble() ?? 0,
        healthScore: (json['healthScore'] as num?)?.toInt() ?? 0,
        testDate: json['testDate']?.toString() ?? '',
        initials: json['initials']?.toString() ?? '',
        dietType: json['dietType']?.toString() ?? 'vegetarian',
      );
}

class DynamicMetric {
  final String name;
  final String value;
  final String unit;
  final String normalRange;
  final String status; // 'good' | 'borderline' | 'concern'
  final String category;
  final String? prevValue;
  final bool isHigher;

  const DynamicMetric({
    required this.name,
    required this.value,
    required this.unit,
    required this.normalRange,
    required this.status,
    required this.category,
    this.prevValue,
    this.isHigher = false,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'value': value,
        'unit': unit,
        'normalRange': normalRange,
        'status': status,
        'category': category,
        'prevValue': prevValue,
        'isHigher': isHigher,
      };

  factory DynamicMetric.fromJson(Map<String, dynamic> json) => DynamicMetric(
        name: json['name']?.toString() ?? '',
        value: json['value']?.toString() ?? '',
        unit: json['unit']?.toString() ?? '',
        normalRange: json['normalRange']?.toString() ?? '',
        status: json['status']?.toString() ?? 'good',
        category: json['category']?.toString() ?? 'General',
        prevValue: json['prevValue']?.toString(),
        isHigher: json['isHigher'] == true,
      );
}

class DynamicMealDay {
  final int day;
  final String date;
  final String dayName;
  final String dayType; // 'weekday' | 'saturday' | 'sunday'
  final String breakfast;
  final String lunch;
  final String eveningSnack;
  final String tea;
  final String dinner;
  final String lateNight;
  final String avoid;
  final String tip;

  const DynamicMealDay({
    required this.day,
    required this.date,
    required this.dayName,
    required this.dayType,
    required this.breakfast,
    required this.lunch,
    required this.eveningSnack,
    required this.tea,
    required this.dinner,
    required this.lateNight,
    required this.avoid,
    required this.tip,
  });

  Map<String, dynamic> toJson() => {
        'day': day,
        'date': date,
        'dayName': dayName,
        'dayType': dayType,
        'breakfast': breakfast,
        'lunch': lunch,
        'eveningSnack': eveningSnack,
        'tea': tea,
        'dinner': dinner,
        'lateNight': lateNight,
        'avoid': avoid,
        'tip': tip,
      };

  factory DynamicMealDay.fromJson(Map<String, dynamic> json) => DynamicMealDay(
        day: (json['day'] as num?)?.toInt() ?? 1,
        date: json['date']?.toString() ?? '',
        dayName: json['dayName']?.toString() ?? '',
        dayType: json['dayType']?.toString() ?? 'weekday',
        breakfast: json['breakfast']?.toString() ?? '',
        lunch: json['lunch']?.toString() ?? '',
        eveningSnack: json['eveningSnack']?.toString() ?? '',
        tea: json['tea']?.toString() ?? '',
        dinner: json['dinner']?.toString() ?? '',
        lateNight: json['lateNight']?.toString() ?? '',
        avoid: json['avoid']?.toString() ?? '',
        tip: json['tip']?.toString() ?? '',
      );
}

class UserReport {
  final UserPatient patient;
  final List<DynamicMetric> metrics;
  final List<DynamicMealDay> mealDays;
  final String systemPrompt;
  final List<Map<String, String>> stopItems;
  final List<Map<String, String>> startItems;
  final List<Map<String, String>> retests;
  final DateTime analyzedAt;
  final String mealPlanStart;

  const UserReport({
    required this.patient,
    required this.metrics,
    required this.mealDays,
    required this.systemPrompt,
    required this.stopItems,
    required this.startItems,
    required this.retests,
    required this.analyzedAt,
    required this.mealPlanStart,
  });

  Map<String, dynamic> toJson() => {
        'patient': patient.toJson(),
        'metrics': metrics.map((m) => m.toJson()).toList(),
        'mealDays': mealDays.map((d) => d.toJson()).toList(),
        'systemPrompt': systemPrompt,
        'stopItems': stopItems,
        'startItems': startItems,
        'retests': retests,
        'analyzedAt': analyzedAt.toIso8601String(),
        'mealPlanStart': mealPlanStart,
      };

  factory UserReport.fromJson(Map<String, dynamic> json) => UserReport(
        patient: UserPatient.fromJson(
            (json['patient'] as Map<String, dynamic>?) ?? {}),
        metrics: (json['metrics'] as List<dynamic>? ?? [])
            .map((m) => DynamicMetric.fromJson(m as Map<String, dynamic>))
            .toList(),
        mealDays: (json['mealDays'] as List<dynamic>? ?? [])
            .map((d) => DynamicMealDay.fromJson(d as Map<String, dynamic>))
            .toList(),
        systemPrompt: json['systemPrompt']?.toString() ?? '',
        stopItems: (json['stopItems'] as List<dynamic>? ?? [])
            .map((s) => Map<String, String>.from(s as Map))
            .toList(),
        startItems: (json['startItems'] as List<dynamic>? ?? [])
            .map((s) => Map<String, String>.from(s as Map))
            .toList(),
        retests: (json['retests'] as List<dynamic>? ?? [])
            .map((s) => Map<String, String>.from(s as Map))
            .toList(),
        analyzedAt: DateTime.tryParse(json['analyzedAt']?.toString() ?? '') ??
            DateTime.now(),
        mealPlanStart: json['mealPlanStart']?.toString() ??
            DateTime.now().toIso8601String(),
      );
}
