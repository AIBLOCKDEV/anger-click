import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/dashboard_stats.dart';
import '../theme/app_theme.dart';
import '../utils/trigger_localization.dart';

enum _TimeFrame { daily, weekly, monthly, yearly }

class ChartsSection extends StatefulWidget {
  const ChartsSection({super.key, required this.stats});

  final DashboardStats stats;

  @override
  State<ChartsSection> createState() => _ChartsSectionState();
}

class _ChartsSectionState extends State<ChartsSection> {
  _TimeFrame _selectedTimeFrame = _TimeFrame.daily;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 760) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildTrendsChart(context)),
              const SizedBox(width: 16),
              Expanded(child: _buildTriggersChart(context)),
            ],
          );
        }
        return Column(
          children: [
            _buildTrendsChart(context),
            const SizedBox(height: 16),
            _buildTriggersChart(context),
          ],
        );
      },
    );
  }

  Widget _buildTrendsChart(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = _getChartData();
    final labels = _getLabels(l10n);
    final maxVal = data.isEmpty ? 0 : data.reduce((a, b) => a > b ? a : b);
    final maxY = maxVal > 0 ? (maxVal * 1.2).ceilToDouble() : 5.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.trendsTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildTimeFrameButton(_TimeFrame.daily, l10n.timeframeDaily),
                const SizedBox(width: 6),
                _buildTimeFrameButton(_TimeFrame.weekly, l10n.timeframeWeekly),
                const SizedBox(width: 6),
                _buildTimeFrameButton(_TimeFrame.monthly, l10n.timeframeMonthly),
                const SizedBox(width: 6),
                _buildTimeFrameButton(_TimeFrame.yearly, l10n.timeframeYearly),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 230,
              child: data.isEmpty
                  ? Center(child: Text(l10n.noChartDataYet))
                  : BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: maxY,
                        barTouchData: BarTouchData(enabled: false),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx >= 0 && idx < labels.length) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      labels[idx],
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 32,
                            ),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        barGroups: List.generate(
                          data.length,
                          (index) => BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: data[index].toDouble(),
                                color: AppTheme.primaryRose,
                                width: data.length > 10 ? 12 : 18,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeFrameButton(_TimeFrame timeFrame, String label) {
    final isSelected = _selectedTimeFrame == timeFrame;
    return Expanded(
      child: ElevatedButton(
        onPressed: () => setState(() => _selectedTimeFrame = timeFrame),
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected
              ? AppTheme.primaryRose
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          foregroundColor: isSelected
              ? Colors.white
              : Theme.of(context).colorScheme.onSurface,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          elevation: isSelected ? 1 : 0,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 11),
        ),
      ),
    );
  }

  List<int> _getChartData() {
    return switch (_selectedTimeFrame) {
      _TimeFrame.daily =>
        widget.stats.last7DaysCounts.map((e) => e.count).toList(),
      _TimeFrame.weekly => widget.stats.isoWeekDailyCounts,
      _TimeFrame.monthly => widget.stats.currentYearMonthlyCounts,
      _TimeFrame.yearly =>
        (widget.stats.yearlyTotals.keys.toList()..sort())
            .map((y) => widget.stats.yearlyTotals[y] ?? 0)
            .toList(),
    };
  }

  List<String> _getLabels(AppLocalizations l10n) {
    final weekdays = [
      l10n.weekdayMon,
      l10n.weekdayTue,
      l10n.weekdayWed,
      l10n.weekdayThu,
      l10n.weekdayFri,
      l10n.weekdaySat,
      l10n.weekdaySun,
    ];
    final months = [
      l10n.monthJan,
      l10n.monthFeb,
      l10n.monthMar,
      l10n.monthApr,
      l10n.monthMay,
      l10n.monthJun,
      l10n.monthJul,
      l10n.monthAug,
      l10n.monthSep,
      l10n.monthOct,
      l10n.monthNov,
      l10n.monthDec,
    ];

    return switch (_selectedTimeFrame) {
      _TimeFrame.daily => widget.stats.last7DaysCounts
          .map((e) => weekdays[(e.weekday - 1).clamp(0, 6)])
          .toList(),
      _TimeFrame.weekly => weekdays,
      _TimeFrame.monthly => months,
      _TimeFrame.yearly => widget.stats.yearlyTotals.keys.toList()..sort(),
    };
  }

  Widget _buildTriggersChart(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tagCounts = widget.stats.triggerCounts;

    if (tagCounts.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(child: Text(l10n.noTriggerDataYet)),
        ),
      );
    }

    final entries = tagCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final colors = [
      AppTheme.primaryRose,
      AppTheme.accentIndigo,
      Colors.teal,
      Colors.amber.shade700,
      Colors.purple,
      Colors.cyan,
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.topTriggersTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 230,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 36,
                  sections: List.generate(
                    entries.length,
                    (index) {
                      final entry = entries[index];
                      return PieChartSectionData(
                        value: entry.value.toDouble(),
                        title:
                            '${localizedTriggerLabel(l10n, entry.key)}\n(${entry.value})',
                        color: colors[index % colors.length],
                        radius: 76,
                        titleStyle: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
