import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/extensions/currency_extensions.dart';
import '../../../core/extensions/date_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../features/gigs/data/gig_model.dart';
import '../../../providers/gig_provider.dart';
import '../../../providers/band_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../services/notification_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final gigs = context.watch<GigProvider>();
    final band = context.watch<BandProvider>();

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _DashboardAppBar(isDark: isDark),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Hero: Next Gig ──────────────────────────────
                _HeroNextGigCard(gig: gigs.nextGig),
                const SizedBox(height: 20),

                // ── Stats row ──────────────────────────────────
                _StatsRow(gigs: gigs),
                const SizedBox(height: 20),

                // ── Notification permission banner ─────────────
                const _NotificationBanner(),
                const SizedBox(height: 8),

                // ── Upcoming gigs ──────────────────────────────
                SectionHeader(
                  title: 'Upcoming Gigs',
                  actionLabel: 'See all',
                  onAction: () => context.go('/gigs'),
                ),
                const SizedBox(height: 14),
                _UpcomingGigsList(gigs: gigs),
                const SizedBox(height: 28),

                // ── Band availability ──────────────────────────
                SectionHeader(
                  title: 'Band',
                  actionLabel: 'Manage',
                  onAction: () => context.go('/band'),
                ),
                const SizedBox(height: 14),
                _BandAvailabilityRow(band: band),
                const SizedBox(height: 28),

                // ── Quick actions ──────────────────────────────
                SectionHeader(title: 'Quick Actions'),
                const SizedBox(height: 14),
                _QuickActions(),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ── App bar ──────────────────────────────────────────────────────────────────

class _DashboardAppBar extends StatelessWidget {
  final bool isDark;
  const _DashboardAppBar({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.read<ThemeProvider>();
    final now = DateTime.now();
    final greeting = now.hour < 12
        ? 'Good morning'
        : now.hour < 17
            ? 'Good afternoon'
            : 'Good evening';

    return SliverAppBar(
      expandedHeight: 110,
      pinned: false,
      floating: true,
      snap: true,
      backgroundColor: Colors.transparent,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        title: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    greeting,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    'GigSplit',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => context.push('/search'),
              icon: const Icon(Icons.search_rounded),
              tooltip: 'Search',
            ),
            IconButton(
              onPressed: themeProvider.toggle,
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
              tooltip: 'Toggle theme',
            ),
          ],
        ),
      ),
    );
  }
}

// ── Hero next gig card ────────────────────────────────────────────────────────

class _HeroNextGigCard extends StatelessWidget {
  final Gig? gig;
  const _HeroNextGigCard({required this.gig});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (gig == null) {
      return GlassCard(
        borderColor: AppColors.accent.withOpacity(0.3),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.accent.withOpacity(0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.music_note_rounded,
                  color: AppColors.accent, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('No upcoming gigs',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text('Add your first gig to get started',
                      style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => context.push('/gigs/new'),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Gig'),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1);
    }

    return GlassCard(
      padding: EdgeInsets.zero,
      borderColor: AppColors.accent.withOpacity(0.35),
      child: InkWell(
        onTap: () => context.push('/gigs/${gig!.id}'),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.accent.withOpacity(0.12),
                AppColors.accent.withOpacity(0.03),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'NEXT GIG',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const Spacer(),
                  GigStatusBadge(status: gig!.status),
                ],
              ),
              const SizedBox(height: 16),
              Text(gig!.venue, style: theme.textTheme.headlineSmall),
              if (gig!.address.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(gig!.address,
                    style: theme.textTheme.bodyMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  _InfoChip(
                    icon: Icons.calendar_today_outlined,
                    label: gig!.date.longDate,
                  ),
                  const SizedBox(width: 10),
                  if (gig!.startTime != null)
                    _InfoChip(
                      icon: Icons.access_time_outlined,
                      label: gig!.startTime!.timeHm,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _StatTile(
                      label: 'Fee',
                      value: gig!.fee.gbpSmart,
                      accent: AppColors.accent,
                    ),
                  ),
                  Expanded(
                    child: _StatTile(
                      label: 'Balance Due',
                      value: gig!.balanceRemaining.gbpSmart,
                      accent: gig!.balanceRemaining > 0
                          ? AppColors.cancelled
                          : AppColors.confirmed,
                    ),
                  ),
                  Expanded(
                    child: _StatTile(
                      label: 'Days Away',
                      value: gig!.daysUntil == 0
                          ? 'Today!'
                          : '${gig!.daysUntil}',
                      accent: gig!.daysUntil <= 1
                          ? AppColors.confirmed
                          : AppColors.accent,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.08);
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 5),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  const _StatTile({
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall),
        const SizedBox(height: 2),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(color: accent),
        ),
      ],
    );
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
            label: "This Month",
            value: gigs.thisMonthEarnings.gbpSmart,
            icon: Icons.trending_up_rounded,
            color: AppColors.confirmed,
            index: 0,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: "Outstanding",
            value: gigs.totalOutstanding.gbpSmart,
            icon: Icons.pending_outlined,
            color: AppColors.awaiting,
            index: 1,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            label: "This Year",
            value: gigs.thisYearEarnings.gbpSmart,
            icon: Icons.bar_chart_rounded,
            color: AppColors.accent,
            index: 2,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final int index;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(value,
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: color, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    )
        .animate(delay: (index * 60).ms)
        .fadeIn(duration: 350.ms)
        .slideY(begin: 0.1, end: 0, duration: 350.ms, curve: Curves.easeOut);
  }
}

// ── Upcoming gigs list ────────────────────────────────────────────────────────

class _UpcomingGigsList extends StatelessWidget {
  final GigProvider gigs;
  const _UpcomingGigsList({required this.gigs});

  @override
  Widget build(BuildContext context) {
    final upcoming = gigs.upcomingGigs.take(3).toList();
    if (upcoming.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            Icon(Icons.event_busy_outlined,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Text('No upcoming gigs',
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      );
    }

    return Column(
      children: upcoming.asMap().entries.map((entry) {
        final g = entry.value;
        final idx = entry.key;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            onTap: () => context.push('/gigs/${g.id}'),
            child: Row(
              children: [
                // Date block
                Container(
                  width: 48,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.accent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        g.date.day.toString(),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      Text(
                        _monthAbbr(g.date.month),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.accent,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(g.venue,
                          style: Theme.of(context).textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 3),
                      Text(
                        g.startTime != null
                            ? '${g.date.shortDate} · ${g.startTime!.timeHm}'
                            : g.date.shortDate,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(g.fee.gbpSmart,
                        style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 4),
                    GigStatusBadge(status: g.status, compact: true),
                  ],
                ),
              ],
            ),
          )
              .animate(delay: (idx * 50).ms)
              .fadeIn(duration: 300.ms)
              .slideX(begin: 0.05, end: 0, duration: 300.ms),
        );
      }).toList(),
    );
  }

  String _monthAbbr(int m) => const [
        '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ][m];
}

// ── Band availability row ─────────────────────────────────────────────────────

class _BandAvailabilityRow extends StatelessWidget {
  final BandProvider band;
  const _BandAvailabilityRow({required this.band});

  @override
  Widget build(BuildContext context) {
    final members = band.allMembers;
    if (members.isEmpty) {
      return AppCard(
        child: Row(
          children: [
            Icon(Icons.group_outlined,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Text('No band members yet',
                style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      );
    }

    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: members.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final m = members[i];
          final color = _hexToColor(m.avatarColor);
          return AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            onTap: () => context.push('/band/${m.id}/edit'),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: color.withOpacity(0.2),
                  child: Text(m.initials,
                      style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w700,
                          fontSize: 14)),
                ),
                const SizedBox(height: 8),
                Text(
                  m.name.split(' ').first,
                  style: Theme.of(context).textTheme.labelMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Color _hexToColor(String hex) {
    final h = hex.replaceAll('#', '');
    return Color(int.parse('FF$h', radix: 16));
  }
}

// ── Quick actions ─────────────────────────────────────────────────────────────

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.add_circle_outline_rounded, 'Add Gig', AppColors.accent,
          () => context.push('/gigs/new')),
      (Icons.person_add_outlined, 'Add Member', AppColors.confirmed,
          () => context.push('/band/new')),
      (Icons.search_rounded, 'Search', AppColors.awaiting,
          () => context.push('/search')),
      (Icons.bar_chart_rounded, 'Earnings', AppColors.paid,
          () => context.go('/money')),
    ];

    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 2.4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: actions.asMap().entries.map((e) {
        final i = e.key;
        final (icon, label, color, onTap) = e.value;
        return AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          onTap: onTap,
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(label, style: Theme.of(context).textTheme.titleSmall),
            ],
          ),
        )
            .animate(delay: (i * 50 + 100).ms)
            .fadeIn(duration: 300.ms)
            .scale(begin: const Offset(0.95, 0.95), end: const Offset(1, 1));
      }).toList(),
    );
  }
}

// ── Notification Permission Banner ────────────────────────────────────────────

class _NotificationBanner extends StatefulWidget {
  const _NotificationBanner();

  @override
  State<_NotificationBanner> createState() => _NotificationBannerState();
}

class _NotificationBannerState extends State<_NotificationBanner> {
  static const _prefKey = 'notif_banner_dismissed';
  bool _dismissed = true; // hidden until prefs loaded
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    // Hidden on web — notifications aren't supported there.
    if (kIsWeb || !NotificationService().isSupported) {
      setState(() { _loading = false; _dismissed = true; });
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _dismissed = prefs.getBool(_prefKey) ?? false;
      _loading = false;
    });
  }

  Future<void> _dismiss() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefKey, true);
    setState(() => _dismissed = true);
  }

  Future<void> _enable() async {
    final granted = await NotificationService().requestPermissions();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(granted
              ? '🔔 Gig reminders enabled!'
              : 'Notifications blocked — enable them in Settings.'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
    await _dismiss();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _dismissed) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.accent.withOpacity(0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.notifications_outlined,
                color: AppColors.accent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Enable Gig Reminders',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  '24 h before + morning of every gig',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: _enable,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.accent,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Enable'),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
            onPressed: _dismiss,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }
}
