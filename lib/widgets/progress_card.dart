import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/dashboard_stats.dart';
import '../theme/app_theme.dart';
import '../utils/date_keys.dart';

class ProgressCard extends StatelessWidget {
  const ProgressCard({
    super.key,
    required this.stats,
    required this.dailyGoal,
  });

  final DashboardStats stats;
  final int dailyGoal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final progressPct =
        ((stats.todayCount / dailyGoal) * 100).clamp(0.0, 100.0);

    final xpCurrentFloor = DateKeys.xpThresholdForLevel(stats.level);
    final xpNext = DateKeys.xpThresholdForLevel(stats.level + 1);
    final xpSpan = xpNext - xpCurrentFloor;
    final xpProgress = xpSpan > 0
        ? ((stats.xp - xpCurrentFloor) / xpSpan).clamp(0.0, 1.0)
        : 0.0;

    late final String statusText;
    Color statusColor = AppTheme.primaryRose;
    IconData? statusIcon;

    if (stats.todayCount >= dailyGoal + 4) {
      statusText = l10n.statusCooldownActive;
      statusColor = Colors.red;
      statusIcon = Icons.pause_circle_filled;
    } else if (stats.todayCount >= dailyGoal + 2) {
      statusText = l10n.statusDangerZone;
      statusColor = Colors.deepOrange;
      statusIcon = Icons.warning_amber_rounded;
    } else if (stats.todayCount >= dailyGoal + 1) {
      statusText = l10n.statusOverLimit;
      statusColor = Colors.orange;
      statusIcon = Icons.warning;
    } else if (progressPct >= 100) {
      statusText = l10n.statusReachedLimit;
    } else if (progressPct > 50) {
      statusText = l10n.statusApproachingLimit;
    } else if (progressPct > 0) {
      statusText = l10n.statusNormalDay;
    } else {
      statusText = l10n.statusZeroToday;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.yourProgressTitle,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.dailyLimitLabel(dailyGoal),
                  style: const TextStyle(fontSize: 12),
                ),
                Text(
                  '${progressPct.round()}%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progressPct / 100,
                minHeight: 8,
                backgroundColor: Colors.grey.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                if (statusIcon != null) ...[
                  Icon(statusIcon, size: 16, color: statusColor),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 12,
                      color: statusIcon != null
                          ? statusColor
                          : Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatTile(
                    value: '${stats.thisWeekCount}',
                    label: l10n.statThisWeek,
                    color: AppTheme.primaryRose,
                    bgColor: AppTheme.softRose.withValues(alpha: 0.25),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatTile(
                    value: '${stats.thisMonthCount}',
                    label: l10n.statThisMonth,
                    color: AppTheme.primaryRose,
                    bgColor: AppTheme.softRose.withValues(alpha: 0.25),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatTile(
                    value: '${stats.thisYearCount}',
                    label: l10n.statThisYear,
                    color: AppTheme.primaryRose,
                    bgColor: AppTheme.softRose.withValues(alpha: 0.25),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatTile(
                    value: '${stats.currentStreak}',
                    label: l10n.statDayStreak,
                    leadingIcon: Icons.local_fire_department,
                    color: Colors.orange.shade700,
                    bgColor: Colors.orange.withValues(alpha: 0.16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.levelLabel(stats.level),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  l10n.xpProgressLabel(stats.xp, xpNext),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: xpProgress,
                minHeight: 6,
                backgroundColor: Colors.grey.withValues(alpha: 0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    required this.color,
    required this.bgColor,
    this.leadingIcon,
  });

  final String value;
  final String label;
  final Color color;
  final Color bgColor;
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: 18, color: color),
                const SizedBox(width: 2),
              ],
              Text(
                value,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
