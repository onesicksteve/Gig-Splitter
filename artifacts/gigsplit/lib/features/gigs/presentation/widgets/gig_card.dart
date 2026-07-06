import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../core/extensions/currency_extensions.dart';
import '../../data/gig_model.dart';

/// Rich gig card displayed in the Gigs list.
class GigCard extends StatelessWidget {
  final Gig gig;
  final int index;

  const GigCard({super.key, required this.gig, required this.index});

  Color _statusColor() => switch (gig.status) {
        GigStatus.confirmed => AppColors.confirmed,
        GigStatus.awaiting  => AppColors.awaiting,
        GigStatus.cancelled => AppColors.cancelled,
        GigStatus.paid      => AppColors.paid,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final statusColor = _statusColor();

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push('/gigs/${gig.id}'),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Coloured left accent bar
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(20),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            gig.venue,
                            style: theme.textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GigStatusBadge(status: gig.status, compact: true),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (gig.address.isNotEmpty) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 13,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              gig.address,
                              style: theme.textTheme.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                    ],
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          gig.date.longDate,
                          style: theme.textTheme.bodySmall,
                        ),
                        if (gig.startTime != null) ...[
                          const SizedBox(width: 8),
                          Icon(
                            Icons.access_time_outlined,
                            size: 13,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            gig.startTime!.timeHm,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _FeePill(
                          label: 'Fee',
                          value: gig.fee.gbpSmart,
                          color: isDark ? AppColors.darkSurface2 : AppColors.lightSurface2,
                        ),
                        const SizedBox(width: 8),
                        if (gig.balanceRemaining > 0)
                          _FeePill(
                            label: 'Due',
                            value: gig.balanceRemaining.gbpSmart,
                            color: AppColors.cancelled.withOpacity(0.12),
                            textColor: AppColors.cancelled,
                          ),
                        const Spacer(),
                        if (gig.isUpcoming && gig.daysUntil >= 0)
                          _DaysChip(days: gig.daysUntil),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    )
        .animate(delay: (index * 40).ms)
        .fadeIn(duration: 300.ms)
        .slideY(begin: 0.05, end: 0, duration: 300.ms, curve: Curves.easeOut);
  }
}

class _FeePill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color? textColor;

  const _FeePill({
    required this.label,
    required this.value,
    required this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label ',
            style: theme.textTheme.labelSmall,
          ),
          Text(
            value,
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _DaysChip extends StatelessWidget {
  final int days;
  const _DaysChip({required this.days});

  @override
  Widget build(BuildContext context) {
    final label = days == 0 ? 'Today!' : days == 1 ? 'Tomorrow' : '$days days';
    final color = days <= 1
        ? AppColors.confirmed
        : days <= 7
            ? AppColors.awaiting
            : AppColors.accent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
