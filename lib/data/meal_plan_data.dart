import 'health_data.dart';

class MealDay {
  final int day;
  final String date;
  final String dayName;
  final DayType dayType;
  final String breakfast;
  final String lunch;
  final String eveningSnack;
  final String tea;
  final String dinner;
  final String lateNight;
  final String avoid;
  final String tip;

  const MealDay({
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
}

enum DayType { weekday, saturday, sunday }

class MealPlanData {
  static List<MealDay> get days {
    final report = HealthData.hasUploadedReport
        ? _reportDays()
        : null;
    return report ?? _defaultDays;
  }

  static List<MealDay>? _reportDays() {
    try {
      final uploaded = HealthData.uploadedMealDays;
      if (uploaded == null || uploaded.isEmpty) return null;
      return uploaded.map((d) => MealDay(
            day: d.day,
            date: d.date,
            dayName: d.dayName,
            dayType: d.dayType == 'saturday'
                ? DayType.saturday
                : d.dayType == 'sunday'
                    ? DayType.sunday
                    : DayType.weekday,
            breakfast: d.breakfast,
            lunch: d.lunch,
            eveningSnack: d.eveningSnack,
            tea: d.tea,
            dinner: d.dinner,
            lateNight: d.lateNight,
            avoid: d.avoid,
            tip: d.tip,
          )).toList();
    } catch (_) {
      return null;
    }
  }

  static MealDay? getTodaysMeal() {
    final allDays = days;
    if (allDays.isEmpty) return null;

    final startDate = HealthData.mealPlanStartDate;
    final now = DateTime.now();
    final diff = now.difference(startDate).inDays;

    if (diff < 0) return allDays[0];
    if (diff < allDays.length) return allDays[diff];
    return allDays[diff % allDays.length];
  }

  static const List<MealDay> _defaultDays = [
    MealDay(day: 1, date: '27 Jun', dayName: 'Saturday', dayType: DayType.saturday, breakfast: 'Poha or daliya + nimbu pani', lunch: '2 roti + dal + sabji (home cooked)', eveningSnack: 'Momra (1 bowl) + ratlami sev (2 tbsp) + chaas', tea: '1 chai + 1 biscuit', dinner: '2 roti + sabji + dahi', lateNight: 'Warm milk only', avoid: 'Excess sev, cola with snacks', tip: 'Momra = low cal. Sev = small qty. No farsan!'),
    MealDay(day: 2, date: '28 Jun', dayName: 'Sunday', dayType: DayType.sunday, breakfast: 'Enjoy! Paratha or outside (1 serving)', lunch: 'Restaurant OK – choose dal/roti, avoid fried', eveningSnack: '1 roadside item (bhel/pani puri or 1 samosa)', tea: 'Chai as usual', dinner: 'Outside dinner OK or home special meal', lateNight: 'NOTHING! Even cheat day – strict!', avoid: 'Overeating all day just because Sunday', tip: 'Cheat SMART! 1 full meal. Not all day!'),
    MealDay(day: 3, date: '29 Jun', dayName: 'Monday', dayType: DayType.weekday, breakfast: 'Poha + sprouted moong + nimbu pani (no sugar)', lunch: '2 roti + dal tadka + lauki sabji + salad', eveningSnack: 'Khaman (2) + green chutney + chaas', tea: '1 chai (half sugar) + toast', dinner: '2 roti + palak dal + cucumber salad', lateNight: 'Warm turmeric milk or 2–3 dates', avoid: 'Glucose-D, samosa, sweet chai', tip: 'Palak = iron. Helps Hb 12.1 go up!'),
    MealDay(day: 4, date: '30 Jun', dayName: 'Tuesday', dayType: DayType.weekday, breakfast: 'Daliya upma + banana + coconut water', lunch: '2 roti + rajma + tinda sabji + salad', eveningSnack: 'Roasted chana + 1 guava', tea: '1 chai (half sugar) + toast', dinner: '2 roti + mix veg + dahi (1 katori)', lateNight: '1 apple or warm milk', avoid: 'Rice dinner, farsan, wafers', tip: 'Rajma = protein + fiber. Lowers cholesterol!'),
    MealDay(day: 5, date: '01 Jul', dayName: 'Wednesday', dayType: DayType.weekday, breakfast: 'Besan chilla (2) + green chutney + nimbu', lunch: '2 roti + moong dal + bhindi + salad', eveningSnack: 'Idra (2) + green chutney + chaas', tea: '1 chai + toast', dinner: 'Khichdi small + kadhi + papad', lateNight: '2–3 dates or turmeric milk', avoid: 'Bread butter, cola, sweet lassi', tip: 'Besan = protein. Great for blood sugar control!'),
    MealDay(day: 6, date: '02 Jul', dayName: 'Thursday', dayType: DayType.weekday, breakfast: 'Oats upma + banana + chaas', lunch: '2 roti + chana dal + methi sabji + salad', eveningSnack: 'Papaya bowl + roasted chana', tea: '1 chai + toast', dinner: '2 roti + paneer sabji (less oil) + salad', lateNight: 'Warm milk or 2 dates', avoid: 'Fried snacks, maida items, cold drink', tip: 'Methi = best for blood sugar control. 2×/week!'),
    MealDay(day: 7, date: '03 Jul', dayName: 'Friday', dayType: DayType.weekday, breakfast: 'Upma + sprouted moong + nimbu pani', lunch: '2 roti + arhar dal + aloo gobi (less oil)', eveningSnack: 'Khaman (2) + chaas or 1 fruit', tea: '1 chai (half sugar) + toast', dinner: '2 roti + dal fry + cucumber raita', lateNight: 'Turmeric milk or 1 apple', avoid: 'Late farsan, Glucose-D, samosa', tip: 'Sprouted moong = best veg protein source!'),
    MealDay(day: 8, date: '04 Jul', dayName: 'Saturday', dayType: DayType.saturday, breakfast: 'Poha or daliya + nimbu pani', lunch: '2 roti + dal + sabji (home cooked)', eveningSnack: 'Momra (1 bowl) + ratlami sev (2 tbsp) + chaas', tea: '1 chai + 1 biscuit', dinner: '2 roti + sabji + dahi', lateNight: 'Warm milk only', avoid: 'Excess sev, cola with snacks', tip: 'Momra = low cal. Sev = small qty. No farsan!'),
    MealDay(day: 9, date: '05 Jul', dayName: 'Sunday', dayType: DayType.sunday, breakfast: 'Enjoy! Paratha or outside (1 serving)', lunch: 'Restaurant OK – choose dal/roti, avoid fried', eveningSnack: '1 roadside item (bhel/pani puri or 1 samosa)', tea: 'Chai as usual', dinner: 'Outside dinner OK or home special meal', lateNight: 'NOTHING! Even cheat day – strict!', avoid: 'Overeating all day', tip: 'Cheat SMART! 1 full meal. Not all day!'),
    MealDay(day: 10, date: '06 Jul', dayName: 'Monday', dayType: DayType.weekday, breakfast: 'Poha + sprouted moong + nimbu pani (no sugar)', lunch: '2 roti + dal tadka + lauki sabji + salad', eveningSnack: 'Khaman (2) + green chutney + chaas', tea: '1 chai (half sugar) + toast', dinner: '2 roti + palak dal + cucumber salad', lateNight: 'Warm turmeric milk or 2–3 dates', avoid: 'Glucose-D, samosa, sweet chai', tip: 'Palak = iron. Helps Hb 12.1 improve!'),
    MealDay(day: 11, date: '07 Jul', dayName: 'Tuesday', dayType: DayType.weekday, breakfast: 'Daliya upma + banana + coconut water', lunch: '2 roti + rajma + tinda sabji + salad', eveningSnack: 'Roasted chana + 1 guava', tea: '1 chai (half sugar) + toast', dinner: '2 roti + mix veg + dahi (1 katori)', lateNight: '1 apple or warm milk', avoid: 'Rice dinner, farsan, wafers', tip: 'Rajma = protein + fiber. Lowers cholesterol!'),
    MealDay(day: 12, date: '08 Jul', dayName: 'Wednesday', dayType: DayType.weekday, breakfast: 'Besan chilla (2) + green chutney + nimbu', lunch: '2 roti + moong dal + bhindi + salad', eveningSnack: 'Idra (2) + green chutney + chaas', tea: '1 chai + toast', dinner: 'Khichdi small + kadhi + papad', lateNight: '2–3 dates or turmeric milk', avoid: 'Bread butter, cola, sweet lassi', tip: 'Besan chilla = high protein breakfast!'),
    MealDay(day: 13, date: '09 Jul', dayName: 'Thursday', dayType: DayType.weekday, breakfast: 'Oats upma + banana + chaas', lunch: '2 roti + chana dal + methi sabji + salad', eveningSnack: 'Papaya bowl + roasted chana', tea: '1 chai + toast', dinner: '2 roti + paneer sabji (less oil) + salad', lateNight: 'Warm milk or 2 dates', avoid: 'Fried snacks, maida, cold drink', tip: 'Methi = natural blood sugar controller!'),
    MealDay(day: 14, date: '10 Jul', dayName: 'Friday', dayType: DayType.weekday, breakfast: 'Upma + sprouted moong + nimbu pani', lunch: '2 roti + arhar dal + aloo gobi (less oil)', eveningSnack: 'Khaman (2) + chaas or 1 fruit', tea: '1 chai (half sugar) + toast', dinner: '2 roti + dal fry + cucumber raita', lateNight: 'Turmeric milk or 1 apple', avoid: 'Late farsan, Glucose-D, samosa', tip: 'Week 2 complete! You\'re doing great!'),
    MealDay(day: 15, date: '11 Jul', dayName: 'Saturday', dayType: DayType.saturday, breakfast: 'Poha or daliya + nimbu pani', lunch: '2 roti + dal + sabji (home cooked)', eveningSnack: 'Momra (1 bowl) + ratlami sev (2 tbsp) + chaas', tea: '1 chai + 1 biscuit', dinner: '2 roti + sabji + dahi', lateNight: 'Warm milk only', avoid: 'Excess sev, cola', tip: 'Halfway there! Keep going!'),
    MealDay(day: 16, date: '12 Jul', dayName: 'Sunday', dayType: DayType.sunday, breakfast: 'Enjoy! Paratha or outside (1 serving)', lunch: 'Restaurant OK – choose dal/roti, avoid fried', eveningSnack: '1 roadside item (bhel/pani puri or 1 samosa)', tea: 'Chai as usual', dinner: 'Outside dinner OK or home special meal', lateNight: 'NOTHING! Even cheat day – strict!', avoid: 'Overeating all day', tip: 'Cheat SMART! Enjoy but don\'t overdo!'),
    MealDay(day: 17, date: '13 Jul', dayName: 'Monday', dayType: DayType.weekday, breakfast: 'Poha + sprouted moong + nimbu pani (no sugar)', lunch: '2 roti + dal tadka + lauki sabji + salad', eveningSnack: 'Khaman (2) + green chutney + chaas', tea: '1 chai (half sugar) + toast', dinner: '2 roti + palak dal + cucumber salad', lateNight: 'Warm turmeric milk or 2–3 dates', avoid: 'Glucose-D, samosa, sweet chai', tip: 'Week 3! Energy should be improving now!'),
    MealDay(day: 18, date: '14 Jul', dayName: 'Tuesday', dayType: DayType.weekday, breakfast: 'Daliya upma + banana + coconut water', lunch: '2 roti + rajma + tinda sabji + salad', eveningSnack: 'Roasted chana + 1 guava', tea: '1 chai (half sugar) + toast', dinner: '2 roti + mix veg + dahi (1 katori)', lateNight: '1 apple or warm milk', avoid: 'Rice dinner, farsan', tip: 'Rajma + exercise = cholesterol going down!'),
    MealDay(day: 19, date: '15 Jul', dayName: 'Wednesday', dayType: DayType.weekday, breakfast: 'Besan chilla (2) + green chutney + nimbu', lunch: '2 roti + moong dal + bhindi + salad', eveningSnack: 'Idra (2) + green chutney + chaas', tea: '1 chai + toast', dinner: 'Khichdi small + kadhi + papad', lateNight: '2–3 dates or turmeric milk', avoid: 'Bread butter, cola', tip: 'Besan = protein. Perfect for blood sugar!'),
    MealDay(day: 20, date: '16 Jul', dayName: 'Thursday', dayType: DayType.weekday, breakfast: 'Oats upma + banana + chaas', lunch: '2 roti + chana dal + methi sabji + salad', eveningSnack: 'Papaya bowl + roasted chana', tea: '1 chai + toast', dinner: '2 roti + paneer sabji (less oil) + salad', lateNight: 'Warm milk or 2 dates', avoid: 'Fried snacks, maida', tip: 'Day 20! Inflammation should be reducing!'),
    MealDay(day: 21, date: '17 Jul', dayName: 'Friday', dayType: DayType.weekday, breakfast: 'Upma + sprouted moong + nimbu pani', lunch: '2 roti + arhar dal + aloo gobi (less oil)', eveningSnack: 'Khaman (2) + chaas or 1 fruit', tea: '1 chai (half sugar) + toast', dinner: '2 roti + dal fry + cucumber raita', lateNight: 'Turmeric milk or 1 apple', avoid: 'Late farsan, Glucose-D', tip: 'Sprouted moong = immune boost too!'),
    MealDay(day: 22, date: '18 Jul', dayName: 'Saturday', dayType: DayType.saturday, breakfast: 'Poha or daliya + nimbu pani', lunch: '2 roti + dal + sabji (home cooked)', eveningSnack: 'Momra (1 bowl) + ratlami sev (2 tbsp) + chaas', tea: '1 chai + 1 biscuit', dinner: '2 roti + sabji + dahi', lateNight: 'Warm milk only', avoid: 'Excess sev, cola', tip: 'Just 8 more days! You\'re crushing it!'),
    MealDay(day: 23, date: '19 Jul', dayName: 'Sunday', dayType: DayType.sunday, breakfast: 'Enjoy! Paratha or outside (1 serving)', lunch: 'Restaurant OK – choose dal/roti, avoid fried', eveningSnack: '1 roadside item (bhel/pani puri or 1 samosa)', tea: 'Chai as usual', dinner: 'Outside dinner OK or home special meal', lateNight: 'NOTHING! Even cheat day – strict!', avoid: 'Overeating all day', tip: 'Last Sunday cheat! Make it count wisely!'),
    MealDay(day: 24, date: '20 Jul', dayName: 'Monday', dayType: DayType.weekday, breakfast: 'Poha + sprouted moong + nimbu pani (no sugar)', lunch: '2 roti + dal tadka + lauki sabji + salad', eveningSnack: 'Khaman (2) + green chutney + chaas', tea: '1 chai (half sugar) + toast', dinner: '2 roti + palak dal + cucumber salad', lateNight: 'Warm turmeric milk or 2–3 dates', avoid: 'Glucose-D, samosa', tip: 'Week 4 final stretch! Retest in 6 days!'),
    MealDay(day: 25, date: '21 Jul', dayName: 'Tuesday', dayType: DayType.weekday, breakfast: 'Daliya upma + banana + coconut water', lunch: '2 roti + rajma + tinda sabji + salad', eveningSnack: 'Roasted chana + 1 guava', tea: '1 chai (half sugar) + toast', dinner: '2 roti + mix veg + dahi (1 katori)', lateNight: '1 apple or warm milk', avoid: 'Rice dinner, farsan', tip: '5 days to retest! Stay disciplined!'),
    MealDay(day: 26, date: '22 Jul', dayName: 'Wednesday', dayType: DayType.weekday, breakfast: 'Besan chilla (2) + green chutney + nimbu', lunch: '2 roti + moong dal + bhindi + salad', eveningSnack: 'Idra (2) + green chutney + chaas', tea: '1 chai + toast', dinner: 'Khichdi small + kadhi + papad', lateNight: '2–3 dates or turmeric milk', avoid: 'Bread butter, cola', tip: '4 days to retest! Extra turmeric milk tonight!'),
    MealDay(day: 27, date: '23 Jul', dayName: 'Thursday', dayType: DayType.weekday, breakfast: 'Oats upma + banana + chaas', lunch: '2 roti + chana dal + methi sabji + salad', eveningSnack: 'Papaya bowl + roasted chana', tea: '1 chai + toast', dinner: '2 roti + paneer sabji (less oil) + salad', lateNight: 'Warm milk or 2 dates', avoid: 'Fried snacks, maida', tip: '3 days to retest! Don\'t give up now!'),
    MealDay(day: 28, date: '24 Jul', dayName: 'Friday', dayType: DayType.weekday, breakfast: 'Upma + sprouted moong + nimbu pani', lunch: '2 roti + arhar dal + aloo gobi (less oil)', eveningSnack: 'Khaman (2) + chaas or 1 fruit', tea: '1 chai (half sugar) + toast', dinner: '2 roti + dal fry + cucumber raita', lateNight: 'Turmeric milk or 1 apple', avoid: 'Late farsan, Glucose-D', tip: '2 days! Maximum discipline these last 2 days!'),
    MealDay(day: 29, date: '25 Jul', dayName: 'Saturday', dayType: DayType.saturday, breakfast: 'Poha or daliya + nimbu pani', lunch: '2 roti + dal + sabji (home cooked)', eveningSnack: 'Momra (1 bowl) + ratlami sev (2 tbsp) + chaas', tea: '1 chai + 1 biscuit', dinner: '2 roti + sabji + dahi', lateNight: 'Warm milk only – strictly!', avoid: 'Excess sev, cola', tip: 'Last Saturday! Keep it clean before retest!'),
    MealDay(day: 30, date: '26 Jul', dayName: 'Sunday', dayType: DayType.sunday, breakfast: 'Enjoy! Paratha or outside (1 serving)', lunch: 'Restaurant OK – choose dal/roti, avoid fried', eveningSnack: '1 roadside item (bhel/pani puri or 1 samosa)', tea: 'Chai as usual', dinner: 'Outside dinner OK or home special meal', lateNight: 'NOTHING! Even today – strict!', avoid: 'Overeating on retest day', tip: 'DAY 30 COMPLETE + RETEST DAY! You did it!'),
  ];
}
