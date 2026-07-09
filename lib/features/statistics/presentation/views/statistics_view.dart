import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pulak_todo/app/core/constants/app_colors.dart';
import 'package:pulak_todo/app/core/theme/theme_controller.dart';
import 'package:pulak_todo/features/statistics/presentation/controllers/statistics_controller.dart';

class StatisticsView extends StatelessWidget {
  const StatisticsView({super.key});

  @override
  Widget build(BuildContext context) {
    final tc = Get.find<ThemeController>();
    final ctrl = Get.find<StatisticsController>();

    return Obx(() => Scaffold(
      backgroundColor: tc.bgColor,
      appBar: AppBar(
        backgroundColor: tc.bgColor,
        title: Text('Statistics', style: GoogleFonts.inter(color: tc.textColor, fontSize: 20, fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary cards
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.6,
              children: [
                _StatCard(tc: tc, label: 'Total Created', value: '${ctrl.totalCreated.value}', color: AppColors.priorityMedium, icon: Icons.add_task),
                _StatCard(tc: tc, label: 'Completed', value: '${ctrl.totalCompleted.value}', color: AppColors.priorityLow, icon: Icons.check_circle_outline),
                _StatCard(tc: tc, label: 'Completion %', value: '${ctrl.completionRate.value.toStringAsFixed(0)}%', color: AppColors.priorityHigh, icon: Icons.percent),
                _StatCard(tc: tc, label: 'Current Streak', value: '${ctrl.currentStreak.value}d', color: const Color(0xFFFFC107), icon: Icons.local_fire_department),
                _StatCard(tc: tc, label: 'Best Streak', value: '${ctrl.longestStreak.value}d', color: const Color(0xFF9C27B0), icon: Icons.emoji_events),
                _StatCard(tc: tc, label: 'Score', value: '${ctrl.productivityScore.value.toStringAsFixed(0)}%', color: const Color(0xFF00BCD4), icon: Icons.star),
              ],
            ).animate().fadeIn(duration: 400.ms),

            const SizedBox(height: 20),

            // Period filter
            _SectionHeader(tc: tc, label: 'Activity'),
            const SizedBox(height: 8),
            Row(
              children: [
                _PeriodTab(tc: tc, ctrl: ctrl, label: 'Weekly', period: 'weekly'),
                const SizedBox(width: 8),
                _PeriodTab(tc: tc, ctrl: ctrl, label: 'Monthly', period: 'monthly'),
                const SizedBox(width: 8),
                _PeriodTab(tc: tc, ctrl: ctrl, label: 'Yearly', period: 'yearly'),
              ],
            ),
            const SizedBox(height: 16),

            // Bar chart
            if (ctrl.chartData.isNotEmpty)
              Container(
                height: 200,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: tc.cardColor, borderRadius: BorderRadius.circular(16)),
                child: BarChart(
                  BarChartData(
                    barGroups: ctrl.chartData.asMap().entries.map((e) => BarChartGroupData(
                      x: e.key,
                      barRods: [
                        BarChartRodData(
                          toY: e.value,
                          color: tc.primaryColor,
                          width: ctrl.chartData.length <= 7 ? 18 : 8,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                        ),
                      ],
                    )).toList(),
                    maxY: ctrl.chartData.isEmpty ? 1 :
                        (ctrl.chartData.reduce((a, b) => a > b ? a : b) + 1).ceilToDouble(),
                    gridData: FlGridData(
                      show: true,
                      getDrawingHorizontalLine: (_) => FlLine(color: tc.surfaceColor, strokeWidth: 1),
                      drawVerticalLine: false,
                    ),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      show: true,
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (v, _) {
                            final idx = v.toInt();
                            if (idx < 0 || idx >= ctrl.chartLabels.length) return const SizedBox.shrink();
                            final label = ctrl.chartLabels[idx];
                            if (label.isEmpty) return const SizedBox.shrink();
                            return Text(label, style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 10));
                          },
                          reservedSize: 24,
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 28,
                          getTitlesWidget: (v, _) => Text(
                            v.toInt().toString(),
                            style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 10),
                          ),
                        ),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                  ),
                ),
              ).animate().fadeIn(duration: 500.ms),

            const SizedBox(height: 20),

            // Pie chart - Category breakdown
            if (ctrl.categoryData.isNotEmpty) ...[
              _SectionHeader(tc: tc, label: 'By Category'),
              const SizedBox(height: 8),
              Container(
                height: 240,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: tc.cardColor, borderRadius: BorderRadius.circular(16)),
                child: _buildPieChart(tc, ctrl),
              ).animate().fadeIn(duration: 600.ms),
            ],

            const SizedBox(height: 80),
          ],
        ),
      ),
    ));
  }

  Widget _buildPieChart(ThemeController tc, StatisticsController ctrl) {
    final colors = [
      tc.primaryColor, tc.secondaryColor, tc.accentColor,
      AppColors.priorityLow, AppColors.priorityHigh,
      const Color(0xFFFFC107), const Color(0xFF9C27B0),
    ];
    final entries = ctrl.categoryData.entries.toList();
    final total = entries.fold<int>(0, (sum, e) => sum + e.value);
    if (total == 0) return Center(child: Text('No data', style: GoogleFonts.inter(color: tc.subtextColor)));

    return Row(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              sections: entries.asMap().entries.map((entry) {
                final idx = entry.key;
                final cat = entry.value;
                return PieChartSectionData(
                  value: cat.value.toDouble(),
                  color: colors[idx % colors.length],
                  radius: 70,
                  title: '${(cat.value / total * 100).toStringAsFixed(0)}%',
                  titleStyle: GoogleFonts.inter(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                );
              }).toList(),
              sectionsSpace: 2,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: entries.asMap().entries.map((entry) {
            final idx = entry.key;
            final cat = entry.value;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: colors[idx % colors.length], shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Text(cat.key, style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 11)),
                  const SizedBox(width: 4),
                  Text('(${cat.value})', style: GoogleFonts.inter(color: tc.textColor, fontSize: 11, fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final ThemeController tc;
  final String label, value;
  final Color color;
  final IconData icon;
  const _StatCard({required this.tc, required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: tc.cardColor,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withAlpha(60)),
    ),
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Icon(icon, color: color, size: 20),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: GoogleFonts.inter(color: tc.textColor, fontSize: 20, fontWeight: FontWeight.bold)),
            Text(label, style: GoogleFonts.inter(color: tc.subtextColor, fontSize: 10)),
          ],
        ),
      ],
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  final ThemeController tc;
  final String label;
  const _SectionHeader({required this.tc, required this.label});

  @override
  Widget build(BuildContext context) => Text(label,
      style: GoogleFonts.inter(color: tc.textColor, fontSize: 16, fontWeight: FontWeight.bold));
}

class _PeriodTab extends StatelessWidget {
  final ThemeController tc;
  final StatisticsController ctrl;
  final String label, period;
  const _PeriodTab({required this.tc, required this.ctrl, required this.label, required this.period});

  @override
  Widget build(BuildContext context) {
    final selected = ctrl.selectedPeriod.value == period;
    return GestureDetector(
      onTap: () => ctrl.setPeriod(period),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? tc.primaryColor : tc.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? tc.primaryColor : tc.subtextColor.withAlpha(80)),
        ),
        child: Text(label,
            style: GoogleFonts.inter(
                color: selected ? Colors.white : tc.subtextColor,
                fontSize: 12,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
      ),
    );
  }
}
