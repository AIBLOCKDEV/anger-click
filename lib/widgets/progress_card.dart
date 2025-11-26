import 'package:flutter/material.dart';
import '../services/data_manager.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    final dataManager = DataManager.instance;
    final appState = dataManager.appState;
    final todayCount = dataManager.getTodayCount();
    final progress = (todayCount / appState.goals.daily * 100).clamp(0, 100);

    final weeklyTotal = appState.weekly.reduce((a, b) => a + b);
    final monthlyCount = appState.monthly[DateTime.now().month - 1];
    final yearlyCount = appState.yearly[DateTime.now().year.toString()] ?? 0;

    final xpForCurrentLevel = dataManager.getXPForLevel(appState.profile.level);
    final xpForNextLevel =
        dataManager.getXPForLevel(appState.profile.level + 1);
    final xpInCurrentLevel = appState.profile.xp - xpForCurrentLevel;
    final xpNeededForNextLevel = xpForNextLevel - xpForCurrentLevel;
    final xpProgress = xpNeededForNextLevel > 0
        ? (xpInCurrentLevel / xpNeededForNextLevel * 100).clamp(0, 100)
        : 0.0;

    String progressText = "Keep going! Every day is a new opportunity.";
    Color progressColor = const Color(0xFFF43F5E);
    IconData? statusIcon;

    if (todayCount >= appState.goals.daily + 4) {
      progressText = "SYSTEM LOCKED!";
      progressColor = Colors.red;
      statusIcon = Icons.local_fire_department;
    } else if (todayCount >= appState.goals.daily + 2) {
      progressText = "DANGER! System will lock soon!";
      progressColor = Colors.deepOrange;
      statusIcon = Icons.warning_amber_rounded;
    } else if (todayCount >= appState.goals.daily + 1) {
      progressText = "WARNING! You're over the limit!";
      progressColor = Colors.orange;
      statusIcon = Icons.warning;
    } else if (progress >= 100) {
      progressText = "You've reached your daily limit. Find ways to calm down.";
      progressColor = const Color(0xFFF43F5E);
    } else if (progress > 50) {
      progressText = "You're approaching your limit. Take deep breaths.";
    } else if (progress > 0) {
      progressText = "It's normal to feel upset once a day—take it easy.";
    } else {
      progressText = "Excellent! No anger episodes today.";
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your Progress',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Daily limit', style: TextStyle(fontSize: 12)),
                Text(
                  '${progress.round()}%',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress / 100,
                minHeight: 8,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(progressColor),
              ),
            ),
            const SizedBox(height: 8),
            const SizedBox(height: 8),
            Row(
              children: [
                if (statusIcon != null) ...[
                  Icon(statusIcon, size: 16, color: progressColor),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: Text(
                    progressText,
                    style: TextStyle(
                        fontSize: 12,
                        color:
                            statusIcon != null ? progressColor : Colors.grey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard('$weeklyTotal', 'this week'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatCard('$monthlyCount', 'this month'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatCard('$yearlyCount', 'this year'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('🔥', style: TextStyle(fontSize: 20)),
                            const SizedBox(width: 4),
                            Text(
                              '${appState.streaks.current}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                          ],
                        ),
                        const Text(
                          'day streak',
                          style: TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Level ${appState.profile.level}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${appState.profile.xp} / $xpForNextLevel XP',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: xpProgress / 100,
                minHeight: 6,
                backgroundColor: Colors.grey[200],
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFECDD3).withOpacity(0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFFF43F5E),
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
