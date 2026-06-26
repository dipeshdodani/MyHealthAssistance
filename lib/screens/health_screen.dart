import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';
import '../data/health_data.dart';
import '../widgets/glass_card.dart';

class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> with SingleTickerProviderStateMixin {
  late TabController _tab;
  final List<String> _tabs = ['All', 'Concerns', 'Borderline', 'Good'];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: _tabs.length, vsync: this);
    _tab.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  List<HealthMetric> get _filteredMetrics {
    switch (_tab.index) {
      case 1: return HealthData.metrics.where((m) => m.status == MetricStatus.concern).toList();
      case 2: return HealthData.metrics.where((m) => m.status == MetricStatus.borderline).toList();
      case 3: return HealthData.metrics.where((m) => m.status == MetricStatus.good).toList();
      default: return HealthData.metrics;
    }
  }

  Color _statusColor(MetricStatus s) {
    switch (s) {
      case MetricStatus.good: return AppColors.success;
      case MetricStatus.borderline: return AppColors.warning;
      case MetricStatus.concern: return AppColors.danger;
    }
  }

  String _statusLabel(MetricStatus s) {
    switch (s) {
      case MetricStatus.good: return '✓ Good';
      case MetricStatus.borderline: return '~ Borderline';
      case MetricStatus.concern: return '! Concern';
    }
  }

  String _statusIcon(MetricStatus s) {
    switch (s) {
      case MetricStatus.good: return '🟢';
      case MetricStatus.borderline: return '🟡';
      case MetricStatus.concern: return '🔴';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            backgroundColor: AppColors.surface,
            expandedHeight: 160,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Health Report', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              background: _buildHeader(),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: _buildTabBar(),
            ),
          ),
        ],
        body: AnimatedBuilder(
          animation: _tab,
          builder: (_, __) => _buildMetricList(),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 56),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.surface, AppColors.background],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Row(
        children: [
          _buildSummaryChip('${HealthData.metrics.where((m) => m.status == MetricStatus.concern).length}', 'Concerns', AppColors.danger),
          const SizedBox(width: 10),
          _buildSummaryChip('${HealthData.metrics.where((m) => m.status == MetricStatus.borderline).length}', 'Borderline', AppColors.warning),
          const SizedBox(width: 10),
          _buildSummaryChip('${HealthData.metrics.where((m) => m.status == MetricStatus.good).length}', 'Good', AppColors.success),
          const Spacer(),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Last tested', style: TextStyle(color: AppColors.textSecondary, fontSize: 10)),
              Text(HealthData.lastTestDate, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryChip(String count, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(count, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w800)),
          Text(label, style: TextStyle(color: color.withAlpha(200), fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      height: 48,
      color: AppColors.surface,
      child: TabBar(
        controller: _tab,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,
        labelColor: AppColors.cyan,
        unselectedLabelColor: AppColors.textSecondary,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: AppColors.cyan.withAlpha(25),
          border: Border.all(color: AppColors.cyan.withAlpha(60)),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelPadding: const EdgeInsets.symmetric(horizontal: 16),
        tabs: _tabs.map((t) => Tab(text: t)).toList(),
      ),
    );
  }

  Widget _buildMetricList() {
    final metrics = _filteredMetrics;
    if (metrics.isEmpty) {
      return Center(
        child: Text('No metrics in this category', style: TextStyle(color: AppColors.textSecondary)),
      );
    }

    // Group by category
    final Map<String, List<HealthMetric>> byCategory = {};
    for (final m in metrics) {
      byCategory.putIfAbsent(m.category, () => []).add(m);
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: byCategory.entries.toList().asMap().entries.map((entry) {
        final i = entry.key;
        final cat = entry.value;
        return _buildCategory(cat.key, cat.value, i).animate(delay: (i * 80).ms).fadeIn().slideY(begin: 0.1, end: 0);
      }).toList(),
    );
  }

  Widget _buildCategory(String name, List<HealthMetric> items, int delay) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
          child: Row(
            children: [
              Container(
                width: 4, height: 16,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryLinear,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(name, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
            ],
          ),
        ),
        ...items.map((m) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _buildMetricCard(m),
        )),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildMetricCard(HealthMetric m) {
    final color = _statusColor(m.status);
    final hasPrev = m.prevValue != null && m.prevValue != '–';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withAlpha(10), AppColors.cardBg],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withAlpha(40)),
      ),
      child: Row(
        children: [
          Text(_statusIcon(m.status), style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(m.name, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text('Normal: ${m.normalRange}', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  Text(
                    '${m.value}${m.unit}',
                    style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  if (hasPrev) ...[
                    const SizedBox(width: 4),
                    Icon(
                      m.isHigher ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                      color: m.isHigher ? AppColors.danger : AppColors.success,
                      size: 14,
                    ),
                  ],
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withAlpha(20),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_statusLabel(m.status), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
