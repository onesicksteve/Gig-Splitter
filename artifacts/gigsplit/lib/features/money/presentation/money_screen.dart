import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/extensions/currency_extensions.dart';
import '../../../core/extensions/date_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../providers/gig_provider.dart';
import '../../gigs/data/gig_model.dart';

class MoneyScreen extends StatelessWidget {
  const MoneyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final gigs = context.watch<GigProvider>();

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor:
                isDark ? AppColors.darkBackground : AppColors.lightBackground,
            title: Text('Money', style: theme.textTheme.headlineSmall),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Total hero ─────────────────────────────────
                _HeroEarningsCard(gigs: gigs),
                const SizedBox(height: 16),

                // ── Stats row ──────────────────────────────────
                _StatsRow(gigs: gigs),
                const SizedBox(height: 28),

                // ── Monthly chart ──────────────────────────────
                SectionHeader(title: 'Monthly Earnings'),
                const SizedBox(height: 14),
                _MonthlyChart(gigs: gigs),
                const SizedBox(height: 28),

                // ── Outstanding ────────────────────────────────
                if (gigs.unpaidGigs.isNotEmpty) ...[
                  SectionHeader(
                    title: 'Outstanding',
                    actionLabel: '${gigs.unpaidGigs.length} gigs',
                    onAction: null,
                  ),
                  const SizedBox(height: 14),
                  ...gigs.unpaidGigs.take(10).map((g) =>
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _PaymentRow(gig: g, outstanding: true),
                      )),
                  const SizedBox(height: 20),
                ],

                // ── Paid gigs ─────────────────────────────────
                if (gigs.paidGigs.isNotEmpty) ...[
                  SectionHeader(
                    title: 'Paid',
                    actionLabel: '${gigs.paidGigs.length} gigs',
                    onAction: null,
                  ),
                  const SizedBox(height: 14),
                  ...gigs.paidGigs.take(20).map((g) =>
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _PaymentRow(gig: g, outstanding: false),
                      )),
                ],

                if (gigs.allGigs.isEmpty)
                  const SizedBox(height: 80),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Hero card ─────────────────────────────────────────────────────────────────

class _HeroEarningsCard extends StatelessWidget {
  final GigProvider gigs;
  const _HeroEarningsCard({required this.gigs});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassCard(
      borderColor: AppColors.confirmed.withOpacity(0.3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.confirmed.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'ALL TIME',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: AppColors.confirmed,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            gigs.totalEarningsAllTime.gbp,
            style: theme.textTheme.displayMedium?.copyWith(
              color: AppColors.confirmed,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text('Total earnings from paid gigs',
              style: theme.textTheme.bodyMedium),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.08);
  }
}

// ── Stats row ─────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final GigProvider gigs;
  const _StatsRow({required this.gigs});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'This Month',
            value: gigs.thisMonthEarnings.gbpSmart,
            color: AppColors.accent,
            icon: Icons.calendar_month_outlined,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            label: 'This Year',
            value: gigs.thisYearEarnings.gbpSmart,
            color: AppColors.paid,
            icon: Icons.bar_chart_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            label: 'Outstanding',
            value: gigs.totalOutstanding.gbpSmart,
            color: AppColors.awaiting,
            icon: Icons.pending_outlined,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 8),
          Text(value,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  )),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

// ── Monthly bar chart ─────────────────────────────────────────────────────────

class _MonthlyChart extends StatelessWidget {
  final GigProvider gigs;
  const _MonthlyChart({required this.gigs});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final earnings = gigs.monthlyEarnings;
    final entries = earnings.entries.toList();

    if (entries.every((e) => e.value == 0)) {
      return AppCard(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text('No earnings recorded yet',
                style: theme.textTheme.bodyMedium),
          ),
        ),
      );
    }

    final maxVal = entries.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final interval = maxVal == 0 ? 100.0 : (maxVal / 4).ceilToDouble();

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: SizedBox(
        height: 200,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: maxVal == 0 ? 100 : maxVal * 1.2,
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) =>
                    isDark ? AppColors.darkSurface3 : AppColors.lightTextPrimary,
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  return BarTooltipItem(
                    rod.toY.gbpSmart,
                    theme.textTheme.labelSmall!.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final idx = value.toInt();
                    if (idx < 0 || idx >= entries.length) {
                      return const SizedBox();
                    }
                    final key = entries[idx].key; // "2025-07"
                    final parts = key.split('-');
                    final monthAbbr = const [
                      '', 'J', 'F', 'M', 'A', 'M', 'J',
                      'J', 'A', 'S', 'O', 'N', 'D'
                    ][int.parse(parts[1])];
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      child: Text(monthAbbr,
                          style: theme.textTheme.labelSmall),
                    );
                  },
                  reservedSize: 22,
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 52,
                  interval: interval,
                  getTitlesWidget: (value, meta) => SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: Text(
                      value.gbpSmart,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ),
              ),
              topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
            ),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: interval,
              getDrawingHorizontalLine: (_) => FlLine(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                strokeWidth: 1,
              ),
            ),
            borderData: FlBorderData(show: false),
            barGroups: entries.asMap().entries.map((e) {
              final idx = e.key;
              final val = e.value.value;
              final isCurrentMonth = idx == entries.length - 1;
              return BarChartGroupData(
                x: idx,
                barRods: [
                  BarChartRodData(
                    toY: val,
                    color: isCurrentMonth
                        ? AppColors.accent
                        : AppColors.accent.withOpacity(0.4),
                    width: 14,
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(5)),
                  ),
                ],
              );
            }).toList(),
          ),
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
        ),
      ),
    ).animate().fadeIn(delay: 100.ms, duration: 400.ms);
  }
}

// ── Payment row ───────────────────────────────────────────────────────────────

class _PaymentRow extends StatelessWidget {
  final Gig gig;
  final bool outstanding;

  const _PaymentRow({required this.gig, required this.outstanding});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = outstanding ? gig.balanceRemaining : gig.fee;
    final color = outstanding ? AppColors.awaiting : AppColors.confirmed;

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      onTap: () => context.push('/gigs/${gig.id}'),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              outstanding
                  ? Icons.pending_outlined
                  : Icons.check_circle_outline_rounded,
              color: color,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(gig.venue, style: theme.textTheme.titleSmall,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 3),
                Text(gig.date.medDate, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount.gbpSmart,
                style: theme.textTheme.titleSmall?.copyWith(color: color),
              ),
              const SizedBox(height: 4),
              PaymentBadge(status: gig.paymentStatus, compact: true),
            ],
          ),
        ],
      ),
    );
  }
}
