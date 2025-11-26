import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/data_manager.dart';
import '../utils/date_utils.dart' as date_utils;
import '../models/app_state.dart';

class ChartsSection extends StatefulWidget {
  const ChartsSection({super.key});

  @override
  State<ChartsSection> createState() => _ChartsSectionState();
}

class _ChartsSectionState extends State<ChartsSection> {
  String _selectedTimeFrame = 'daily';
  final DataManager _dataManager = DataManager.instance;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 600) {
          return Row(
            children: [
              Expanded(
                child: _buildTrendsChart(),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTriggersChart(),
              ),
            ],
          );
        } else {
          return Column(
            children: [
              _buildTrendsChart(),
              const SizedBox(height: 16),
              _buildTriggersChart(),
            ],
          );
        }
      },
    );
  }

  Widget _buildTrendsChart() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Trends',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildTimeFrameButton('daily', 'Daily'),
                const SizedBox(width: 8),
                _buildTimeFrameButton('weekly', 'Weekly'),
                const SizedBox(width: 8),
                _buildTimeFrameButton('monthly', 'Monthly'),
                const SizedBox(width: 8),
                _buildTimeFrameButton('yearly', 'Yearly'),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: _getMaxY(),
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final labels = _getLabels();
                          if (value.toInt() < labels.length) {
                            return Text(
                              labels[value.toInt()],
                              style: const TextStyle(fontSize: 10),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                      ),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  gridData: FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: _getBarGroups(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeFrameButton(String timeFrame, String label) {
    final isSelected = _selectedTimeFrame == timeFrame;
    return Expanded(
      child: ElevatedButton(
        onPressed: () {
          setState(() {
            _selectedTimeFrame = timeFrame;
          });
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected
              ? const Color(0xFFF43F5E)
              : Colors.grey[200],
          foregroundColor: isSelected ? Colors.white : const Color(0xFF1F2937),
          padding: const EdgeInsets.symmetric(vertical: 8),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ),
    );
  }

  List<BarChartGroupData> _getBarGroups() {
    final data = _getChartData();
    return List.generate(
      data.length,
      (index) => BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: data[index].toDouble(),
            color: const Color(0xFFF43F5E),
            width: 20,
          ),
        ],
      ),
    );
  }

  List<int> _getChartData() {
    final appState = _dataManager.appState;
    switch (_selectedTimeFrame) {
      case 'daily':
        final result = <int>[];
        for (int i = 6; i >= 0; i--) {
          final date = DateTime.now().subtract(Duration(days: i));
          final dateStr = date_utils.getFormattedDate(date);
          final entry = appState.daily.firstWhere(
            (e) => e.date == dateStr,
            orElse: () => DailyEntry(date: dateStr, count: 0),
          );
          result.add(entry.count);
        }
        return result;
      case 'weekly':
        return appState.weekly;
      case 'monthly':
        return appState.monthly;
      case 'yearly':
        final years = appState.yearly.keys.toList()..sort();
        return years.map((year) => appState.yearly[year] ?? 0).toList();
      default:
        return [];
    }
  }

  List<String> _getLabels() {
    final appState = _dataManager.appState;
    switch (_selectedTimeFrame) {
      case 'daily':
        return List.generate(7, (i) {
          final date = DateTime.now().subtract(Duration(days: 6 - i));
          return ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'][date.weekday % 7];
        });
      case 'weekly':
        return ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
      case 'monthly':
        return ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      case 'yearly':
        final years = appState.yearly.keys.toList()..sort();
        return years;
      default:
        return [];
    }
  }

  double _getMaxY() {
    final data = _getChartData();
    if (data.isEmpty) return 10;
    final max = data.reduce((a, b) => a > b ? a : b);
    return max > 0 ? (max * 1.2).ceilToDouble() : 10;
  }

  Widget _buildTriggersChart() {
    final appState = _dataManager.appState;
    final tagCounts = <String, int>{};
    
    for (var entry in appState.history) {
      if (entry.tags != null) {
        for (var tag in entry.tags!) {
          tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
        }
      }
    }

    if (tagCounts.isEmpty) {
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: Text('No trigger data yet'),
          ),
        ),
      );
    }

    final labels = tagCounts.keys.toList();
    final data = tagCounts.values.toList();
    final colors = [
      Colors.red,
      Colors.blue,
      Colors.yellow,
      Colors.cyan,
      Colors.purple,
    ];

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Top Triggers',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: List.generate(
                    labels.length,
                    (index) => PieChartSectionData(
                      value: data[index].toDouble(),
                      title: labels[index],
                      color: colors[index % colors.length],
                      radius: 80,
                      titleStyle: const TextStyle(fontSize: 12),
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
}

