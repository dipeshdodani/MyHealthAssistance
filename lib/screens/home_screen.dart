import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../theme/app_colors.dart';
import '../data/health_data.dart';
import '../data/meal_plan_data.dart';
import '../widgets/glass_card.dart';
import 'chat_screen.dart';
import 'food_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scoreAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: 1800.ms);
    _scoreAnim = Tween<double>(begin: 0, end: HealthData.healthScore / 100)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    Future.delayed(400.ms, () => _controller.forward());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    if (h < 21) return 'Good Evening';
    return 'Good Night';
  }

  int _daysUntil(String dateStr) {
    try {
      final parts = dateStr.split('-');
      final target = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
      return target.difference(DateTime.now()).inDays;
    } catch (_) {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = MealPlanData.getTodaysMeal();
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF060A1C), Color(0xFF080C20)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverToBoxAdapter(child: _buildHealthScoreCard()),
          SliverToBoxAdapter(child: _buildConcernSection()),
          SliverToBoxAdapter(child: _buildQuickActions(context)),
          if (today != null) SliverToBoxAdapter(child: _buildTodaysMeal(today)),
          SliverToBoxAdapter(child: _buildRetestCountdown()),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_greeting()}, 👋',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ).animate().fadeIn(delay: 100.ms),
              GradientText(
                text: 'Dipesh Dodani',
                colors: AppColors.primaryGradient,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
              ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.2, end: 0),
              Text(
                DateFormat('EEEE, d MMM yyyy').format(DateTime.now()),
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ).animate().fadeIn(delay: 300.ms),
            ],
          ),
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryLinear,
            ),
            padding: const EdgeInsets.all(10),
            child: const Icon(Icons.notifications_rounded, color: Colors.white, size: 22),
          ).animate(delay: 200.ms).scale(),
        ],
      ),
    );
  }

  Widget _buildHealthScoreCard() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: GradientCard(
        colors: const [Color(0xFF131836), Color(0xFF0B0E22)],
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            AnimatedBuilder(
              animation: _scoreAnim,
              builder: (_, __) => SizedBox(
                width: 110,
                height: 110,
                child: CustomPaint(
                  painter: _ScorePainter(_scoreAnim.value),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${(_scoreAnim.value * 100).toInt()}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '/ 100',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Health Score',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Last checked: ${HealthData.lastTestDate}',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  _buildScoreStat('Concerns', '${HealthData.concerns.length}', AppColors.danger),
                  const SizedBox(height: 4),
                  _buildScoreStat('Borderline', '${HealthData.borderlines.length}', AppColors.warning),
                  const SizedBox(height: 4),
                  _buildScoreStat('Good', '${HealthData.goodOnes.length}', AppColors.success),
                ],
              ),
            ),
          ],
        ),
      ).animate(delay: 300.ms).fadeIn(duration: 600.ms).slideY(begin: 0.2, end: 0),
    );
  }

  Widget _buildScoreStat(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        const Spacer(),
        Text(value, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _buildConcernSection() {
    final topConcerns = HealthData.concerns.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 18,
                decoration: BoxDecoration(
                  gradient: AppColors.dangerLinear,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Priority Alerts',
                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 8),
              StatusBadge(text: '${HealthData.concerns.length} Items', color: AppColors.danger),
            ],
          ),
        ),
        SizedBox(
          height: 120,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: topConcerns.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, i) {
              final m = topConcerns[i];
              return _buildConcernChip(m, i)
                  .animate(delay: (i * 80).ms)
                  .fadeIn()
                  .slideX(begin: 0.3, end: 0);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildConcernChip(HealthMetric m, int i) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1F0A15), Color(0xFF160712)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.danger.withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.danger.withAlpha(30),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_categoryIcon(m.category), color: AppColors.danger, size: 18),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                m.name,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                '${m.value} ${m.unit}',
                style: TextStyle(color: AppColors.dangerLight, fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3, height: 18,
                decoration: BoxDecoration(gradient: AppColors.primaryLinear, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 10),
              const Text('Quick Actions', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _buildActionCard(
                context,
                icon: Icons.chat_bubble_rounded,
                label: 'Ask AI',
                sublabel: 'Health questions',
                colors: AppColors.cyanGradient,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ChatScreen())),
              )),
              const SizedBox(width: 12),
              Expanded(child: _buildActionCard(
                context,
                icon: Icons.camera_alt_rounded,
                label: 'Food Check',
                sublabel: 'Snap & analyze',
                colors: AppColors.purpleGradient,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FoodScreen())),
              )),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildActionCard(
                context,
                icon: Icons.restaurant_menu_rounded,
                label: 'Meal Plan',
                sublabel: 'Today\'s meals',
                colors: AppColors.successGradient,
                onTap: () {},
              )),
              const SizedBox(width: 12),
              Expanded(child: _buildActionCard(
                context,
                icon: Icons.monitor_heart_rounded,
                label: 'My Report',
                sublabel: '26 parameters',
                colors: AppColors.warningGradient,
                onTap: () {},
              )),
            ],
          ),
        ],
      ).animate(delay: 400.ms).fadeIn(duration: 500.ms).slideY(begin: 0.2, end: 0),
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String sublabel,
    required List<Color> colors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [colors[0].withAlpha(30), colors[1].withAlpha(20)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colors[0].withAlpha(60)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: colors),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(height: 10),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
            Text(sublabel, style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaysMeal(MealDay today) {
    final typeColor = today.dayType == DayType.sunday
        ? AppColors.warning
        : today.dayType == DayType.saturday
            ? AppColors.purple
            : AppColors.cyan;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3, height: 18,
                decoration: BoxDecoration(
                  color: typeColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              const Text('Today\'s Meal', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
              const Spacer(),
              StatusBadge(
                text: today.dayType == DayType.sunday ? 'Cheat Day! 🎉' : today.dayType == DayType.saturday ? 'Saturday' : 'Healthy',
                color: typeColor,
              ),
            ],
          ),
          const SizedBox(height: 12),
          GradientCard(
            colors: [Color(0xFF111530), Color(0xFF080C20)],
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _mealRow('🌅', 'Breakfast (11am)', today.breakfast),
                _mealRow('🍽️', 'Lunch (2pm)', today.lunch),
                _mealRow('🥤', 'Eve Snack (4pm)', today.eveningSnack),
                _mealRow('☕', 'Tea (7pm)', today.tea),
                _mealRow('🌙', 'Dinner (8:30pm)', today.dinner),
                _mealRow('🚫', 'Avoid Today', today.avoid, isAvoid: true),
                if (today.tip.isNotEmpty) ...[
                  const Divider(color: Color(0xFF1E2347), height: 20),
                  Row(
                    children: [
                      Text('💡 ', style: const TextStyle(fontSize: 14)),
                      Expanded(
                        child: Text(
                          today.tip,
                          style: TextStyle(color: AppColors.cyan, fontSize: 12, fontStyle: FontStyle.italic),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ).animate(delay: 500.ms).fadeIn(duration: 500.ms),
    );
  }

  Widget _mealRow(String emoji, String label, String value, {bool isAvoid = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 8),
          SizedBox(
            width: 110,
            child: Text(label, style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: isAvoid ? AppColors.dangerLight : Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetestCountdown() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3, height: 18,
                decoration: BoxDecoration(gradient: AppColors.warningLinear, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 10),
              const Text('Retest Schedule', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 12),
          ...HealthData.retests.asMap().entries.map((e) {
            final r = e.value;
            final days = _daysUntil(r['daysKey']!);
            final isPast = days < 0;
            final isUrgent = days >= 0 && days <= 7;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isPast
                        ? [Color(0xFF0F180F), Color(0xFF0A0F0A)]
                        : isUrgent
                            ? [Color(0xFF1F1400), Color(0xFF150E00)]
                            : [Color(0xFF111529), Color(0xFF0A0D1C)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isPast
                        ? AppColors.success.withAlpha(40)
                        : isUrgent
                            ? AppColors.warning.withAlpha(80)
                            : AppColors.border,
                  ),
                ),
                child: Row(
                  children: [
                    Column(
                      children: [
                        Text(
                          isPast ? '✓' : '$days',
                          style: TextStyle(
                            color: isPast ? AppColors.success : isUrgent ? AppColors.warning : AppColors.cyan,
                            fontSize: isPast ? 22 : 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          isPast ? 'Done' : 'days',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 10),
                        ),
                      ],
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r['date']!, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                          Text(r['tests']!, style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                          Text(r['targets']!, style: TextStyle(color: AppColors.cyan.withAlpha(180), fontSize: 10)),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate(delay: (e.key * 100).ms).fadeIn().slideX(begin: 0.2, end: 0),
            );
          }),
        ],
      ).animate(delay: 600.ms).fadeIn(duration: 500.ms),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Lipid Profile': return Icons.water_drop_rounded;
      case 'Diabetes': return Icons.show_chart_rounded;
      case 'Liver': return Icons.monitor_heart_rounded;
      case 'Inflammation': return Icons.local_fire_department_rounded;
      case 'Vitamins': return Icons.wb_sunny_rounded;
      case 'CBC': return Icons.opacity_rounded;
      case 'Kidney': return Icons.science_rounded;
      default: return Icons.health_and_safety_rounded;
    }
  }
}

class _ScorePainter extends CustomPainter {
  final double value;
  _ScorePainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    const strokeWidth = 10.0;

    // Background track
    final trackPaint = Paint()
      ..color = AppColors.border
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, trackPaint);

    // Gradient arc
    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * value;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final shader = const LinearGradient(
      colors: [AppColors.cyan, AppColors.purple],
    ).createShader(rect);

    final arcPaint = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, startAngle, sweepAngle, false, arcPaint);

    // Glow
    final glowPaint = Paint()
      ..color = AppColors.cyan.withAlpha(40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 8
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawArc(rect, startAngle, sweepAngle, false, glowPaint);
  }

  @override
  bool shouldRepaint(_ScorePainter old) => old.value != value;
}
