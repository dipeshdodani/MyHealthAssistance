import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';
import '../data/meal_plan_data.dart';
import '../widgets/glass_card.dart';

class MealPlanScreen extends StatefulWidget {
  const MealPlanScreen({super.key});

  @override
  State<MealPlanScreen> createState() => _MealPlanScreenState();
}

class _MealPlanScreenState extends State<MealPlanScreen> {
  late int _selectedDay;
  late ScrollController _dayScroll;

  @override
  void initState() {
    super.initState();
    final today = MealPlanData.getTodaysMeal();
    _selectedDay = today?.day ?? 1;
    _dayScroll = ScrollController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final offset = (_selectedDay - 1) * 70.0 - 100;
      if (_dayScroll.hasClients) {
        _dayScroll.animateTo(offset.clamp(0, double.infinity), duration: 500.ms, curve: Curves.easeOut);
      }
    });
  }

  @override
  void dispose() {
    _dayScroll.dispose();
    super.dispose();
  }

  MealDay get _currentDay => MealPlanData.days[_selectedDay - 1];

  Color _dayColor(DayType type) {
    switch (type) {
      case DayType.sunday: return AppColors.warning;
      case DayType.saturday: return AppColors.purple;
      case DayType.weekday: return AppColors.cyan;
    }
  }

  @override
  Widget build(BuildContext context) {
    final meal = _currentDay;
    final typeColor = _dayColor(meal.dayType);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.surface,
            expandedHeight: 110,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('30-Day Meal Plan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.surface, AppColors.background],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(child: _buildDaySelector()),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Day header
                  GradientCard(
                    colors: [typeColor.withAlpha(40), AppColors.cardBg],
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Container(
                          width: 56, height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: [typeColor.withAlpha(80), typeColor.withAlpha(40)]),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Center(
                            child: Text(
                              'D${meal.day}',
                              style: TextStyle(color: typeColor, fontSize: 18, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(meal.dayName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                              Text(meal.date, style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                            ],
                          ),
                        ),
                        StatusBadge(
                          text: meal.dayType == DayType.sunday ? '🎉 Cheat Day' : meal.dayType == DayType.saturday ? '😊 Easy Day' : '💪 Healthy',
                          color: typeColor,
                        ),
                      ],
                    ),
                  ).animate().fadeIn(duration: 300.ms),
                  const SizedBox(height: 16),

                  // Meals
                  ...[
                    _MealEntry('🌅', 'Breakfast', '11:00 AM', meal.breakfast, AppColors.warningLight),
                    _MealEntry('🍽️', 'Lunch', '2:00–2:30 PM', meal.lunch, AppColors.successLight),
                    _MealEntry('🥤', 'Evening Snack', '4:00 PM', meal.eveningSnack, AppColors.cyanDark),
                    _MealEntry('☕', 'Tea', '7:00 PM', meal.tea, AppColors.purpleLight),
                    _MealEntry('🌙', 'Dinner', '8:30 PM', meal.dinner, AppColors.blue),
                    _MealEntry('⭐', 'Late Night Max', '12:00 AM', meal.lateNight, AppColors.textSecondary),
                  ].asMap().entries.map((e) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildMealCard(e.value).animate(delay: (e.key * 60).ms).fadeIn().slideX(begin: 0.1, end: 0),
                  )),

                  const SizedBox(height: 6),
                  // Avoid card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF200A0A), Color(0xFF140606)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.danger.withAlpha(60)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withAlpha(30),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.block_rounded, color: AppColors.danger, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Avoid Today', style: TextStyle(color: AppColors.dangerLight, fontSize: 12, fontWeight: FontWeight.w700)),
                              const SizedBox(height: 2),
                              Text(meal.avoid, style: const TextStyle(color: Colors.white, fontSize: 13)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ).animate(delay: 400.ms).fadeIn(),

                  if (meal.tip.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [AppColors.cyan.withAlpha(15), AppColors.cardBg]),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.cyan.withAlpha(40)),
                      ),
                      child: Row(
                        children: [
                          const Text('💡', style: TextStyle(fontSize: 20)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              meal.tip,
                              style: TextStyle(color: AppColors.cyan, fontSize: 13, fontStyle: FontStyle.italic),
                            ),
                          ),
                        ],
                      ),
                    ).animate(delay: 500.ms).fadeIn(),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDaySelector() {
    return SizedBox(
      height: 74,
      child: ListView.separated(
        controller: _dayScroll,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        itemCount: MealPlanData.days.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final day = MealPlanData.days[i];
          final isSelected = day.day == _selectedDay;
          final color = _dayColor(day.dayType);
          return GestureDetector(
            onTap: () => setState(() => _selectedDay = day.day),
            child: AnimatedContainer(
              duration: 250.ms,
              width: 58,
              decoration: BoxDecoration(
                gradient: isSelected
                    ? LinearGradient(colors: [color, color.withAlpha(150)])
                    : null,
                color: isSelected ? null : AppColors.cardBg,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? color : AppColors.border,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'D${day.day}',
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                  Text(
                    day.date.split(' ')[0],
                    style: TextStyle(
                      color: isSelected ? Colors.white.withAlpha(200) : AppColors.textMuted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMealCard(_MealEntry entry) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: entry.color.withAlpha(40)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Text(entry.emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 2),
              Container(width: 1, height: 30, color: entry.color.withAlpha(60)),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(entry.label, style: TextStyle(color: entry.color, fontSize: 12, fontWeight: FontWeight.w700)),
                    const Spacer(),
                    Text(entry.time, style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(entry.value, style: const TextStyle(color: Colors.white, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MealEntry {
  final String emoji;
  final String label;
  final String time;
  final String value;
  final Color color;
  const _MealEntry(this.emoji, this.label, this.time, this.value, this.color);
}
