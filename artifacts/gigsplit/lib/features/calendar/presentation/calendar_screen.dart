import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/extensions/date_extensions.dart';
import '../../../core/extensions/currency_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../features/gigs/data/gig_model.dart';
import '../../../providers/gig_provider.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _format = CalendarFormat.month;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final gigProvider = context.watch<GigProvider>();

    final selected = _selectedDay ?? DateTime.now();
    final dayGigs = gigProvider.gigsOnDate(selected);
    final monthGigs = gigProvider.gigsInMonth(_focusedDay);

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // App bar
          SliverAppBar(
            pinned: true,
            floating: false,
            backgroundColor:
                isDark ? AppColors.darkBackground : AppColors.lightBackground,
            title: Text('Calendar', style: theme.textTheme.headlineSmall),
            actions: [
              IconButton(
                onPressed: () {
                  setState(() {
                    _focusedDay = DateTime.now();
                    _selectedDay = DateTime.now();
                  });
                },
                icon: const Icon(Icons.today_outlined),
                tooltip: 'Go to today',
              ),
              const SizedBox(width: 8),
            ],
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Month summary strip ──
                AppCard(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 14),
                  child: Row(
                    children: [
                      _MonthStat(
                          label: 'Gigs',
                          value: '${monthGigs.length}',
                          color: AppColors.accent),
                      const _Divider(),
                      _MonthStat(
                          label: 'Confirmed',
                          value: '${monthGigs.where((g) => g.status == GigStatus.confirmed).length}',
                          color: AppColors.confirmed),
                      const _Divider(),
                      _MonthStat(
                          label: 'Earnings',
                          value: monthGigs
                              .where((g) =>
                                  g.paymentStatus == PaymentStatus.paid)
                              .fold(0.0, (s, g) => s + g.fee)
                              .gbpSmart,
                          color: AppColors.awaiting),
                    ],
                  ),
                ).animate().fadeIn(duration: 350.ms),
                const SizedBox(height: 16),

                // ── Calendar widget ──
                AppCard(
                  padding: const EdgeInsets.all(12),
                  child: TableCalendar<Gig>(
                    firstDay: DateTime(2020),
                    lastDay: DateTime(2035),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (d) =>
                        isSameDay(_selectedDay, d),
                    calendarFormat: _format,
                    onFormatChanged: (f) => setState(() => _format = f),
                    onDaySelected: (selected, focused) {
                      setState(() {
                        _selectedDay = selected;
                        _focusedDay = focused;
                      });
                    },
                    onPageChanged: (focused) {
                      setState(() => _focusedDay = focused);
                    },
                    eventLoader: (day) => gigProvider.gigsOnDate(day),
                    startingDayOfWeek: StartingDayOfWeek.monday,
                    calendarStyle: CalendarStyle(
                      outsideDaysVisible: false,
                      todayDecoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.25),
                        shape: BoxShape.circle,
                      ),
                      todayTextStyle: TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                      selectedDecoration: const BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                      selectedTextStyle: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                      markerDecoration: const BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                      ),
                      markersMaxCount: 3,
                      defaultTextStyle: TextStyle(
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                      weekendTextStyle: TextStyle(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                      outsideTextStyle: TextStyle(
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.lightTextTertiary,
                      ),
                      weekNumberTextStyle: const TextStyle(fontSize: 10),
                      cellMargin: const EdgeInsets.all(4),
                    ),
                    headerStyle: HeaderStyle(
                      formatButtonVisible: true,
                      titleCentered: true,
                      formatButtonDecoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: AppColors.accent.withOpacity(0.3)),
                      ),
                      formatButtonTextStyle: TextStyle(
                        color: AppColors.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      titleTextStyle: theme.textTheme.titleMedium!,
                      leftChevronIcon: Icon(
                        Icons.chevron_left_rounded,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                      rightChevronIcon: Icon(
                        Icons.chevron_right_rounded,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                      decoration: const BoxDecoration(),
                      headerPadding:
                          const EdgeInsets.symmetric(vertical: 8),
                    ),
                    daysOfWeekStyle: DaysOfWeekStyle(
                      weekdayStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.lightTextTertiary,
                      ),
                      weekendStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.darkTextTertiary
                            : AppColors.lightTextTertiary,
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: 50.ms, duration: 400.ms),
                const SizedBox(height: 20),

                // ── Selected day header ──
                Row(
                  children: [
                    Text(
                      selected.relativeLabel == 'Today'
                          ? 'Today  ·  ${selected.longDate}'
                          : selected.longDate,
                      style: theme.textTheme.titleMedium,
                    ),
                    const Spacer(),
                    IconButton.filled(
                      onPressed: () => context.push(
                        '/gigs/new',
                        extra: {'date': selected},
                      ),
                      icon: const Icon(Icons.add, size: 20),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(40, 40),
                      ),
                      tooltip: 'Add gig on this day',
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ── Day's gigs ──
                if (dayGigs.isEmpty)
                  AppCard(
                    child: Row(
                      children: [
                        Icon(Icons.event_available_outlined,
                            color:
                                theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: 12),
                        Text('No gigs on this day',
                            style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 250.ms)
                else
                  ...dayGigs.map((g) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _CalendarGigCard(gig: g),
                      )),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MonthStat(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: color, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 28,
      color: Theme.of(context).dividerColor,
      margin: const EdgeInsets.symmetric(horizontal: 8),
    );
  }
}

class _CalendarGigCard extends StatelessWidget {
  final Gig gig;
  const _CalendarGigCard({required this.gig});

  Color _statusColor() => switch (gig.status) {
        GigStatus.confirmed => AppColors.confirmed,
        GigStatus.awaiting  => AppColors.awaiting,
        GigStatus.cancelled => AppColors.cancelled,
        GigStatus.paid      => AppColors.paid,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _statusColor();

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push('/gigs/${gig.id}'),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: color,
                borderRadius:
                    const BorderRadius.horizontal(left: Radius.circular(20)),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(gig.venue,
                              style: theme.textTheme.titleSmall),
                          if (gig.startTime != null) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.access_time_outlined,
                                    size: 13,
                                    color: theme
                                        .colorScheme.onSurfaceVariant),
                                const SizedBox(width: 4),
                                Text(gig.startTime!.timeHm,
                                    style: theme.textTheme.bodySmall),
                                if (gig.finishTime != null) ...[
                                  Text(' — ',
                                      style: theme.textTheme.bodySmall),
                                  Text(gig.finishTime!.timeHm,
                                      style: theme.textTheme.bodySmall),
                                ],
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(gig.fee.gbpSmart,
                            style: theme.textTheme.titleSmall),
                        const SizedBox(height: 4),
                        GigStatusBadge(
                            status: gig.status, compact: true),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
