import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../providers/band_provider.dart';
import '../data/member_model.dart';

class BandScreen extends StatefulWidget {
  const BandScreen({super.key});

  @override
  State<BandScreen> createState() => _BandScreenState();
}

class _BandScreenState extends State<BandScreen> {
  final _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final band = context.watch<BandProvider>();

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            pinned: true,
            floating: true,
            snap: true,
            backgroundColor:
                isDark ? AppColors.darkBackground : AppColors.lightBackground,
            title: _showSearch
                ? TextField(
                    controller: _searchController,
                    autofocus: true,
                    onChanged: band.setSearchQuery,
                    decoration: InputDecoration(
                      hintText: 'Search members…',
                      border: InputBorder.none,
                      hintStyle: theme.textTheme.bodyLarge,
                      contentPadding: EdgeInsets.zero,
                    ),
                  )
                : Text('Band', style: theme.textTheme.headlineSmall),
            actions: [
              IconButton(
                onPressed: () {
                  setState(() => _showSearch = !_showSearch);
                  if (!_showSearch) {
                    _searchController.clear();
                    band.setSearchQuery('');
                  }
                },
                icon:
                    Icon(_showSearch ? Icons.close : Icons.search_rounded),
              ),
              const SizedBox(width: 8),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ── Availability summary ──────────────────────
                if (band.allMembers.isNotEmpty) ...[
                  _AvailabilitySummary(band: band),
                  const SizedBox(height: 20),
                ],

                // ── Member list ───────────────────────────────
                if (band.filteredMembers.isEmpty)
                  EmptyState(
                    icon: Icons.group_outlined,
                    title: 'No band members',
                    subtitle: 'Add your bandmates to track availability',
                    actionLabel: 'Add Member',
                    onAction: () => context.push('/band/new'),
                  )
                else
                  ...band.filteredMembers.asMap().entries.map((e) {
                    final idx = e.key;
                    final m = e.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _MemberCard(member: m, index: idx),
                    );
                  }),
              ]),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/band/new'),
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Add Member'),
      ).animate().slideY(begin: 1, end: 0, duration: 300.ms),
    );
  }
}

class _AvailabilitySummary extends StatelessWidget {
  final BandProvider band;
  const _AvailabilitySummary({required this.band});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          _AvailStat(
            value: '${band.availableCount}',
            label: 'Available',
            color: AppColors.available,
          ),
          _Divider(),
          _AvailStat(
            value: '${band.maybeCount}',
            label: 'Maybe',
            color: AppColors.maybe,
          ),
          _Divider(),
          _AvailStat(
            value: '${band.unavailableCount}',
            label: 'Unavailable',
            color: AppColors.unavailable,
          ),
          _Divider(),
          _AvailStat(
            value: '${band.allMembers.length}',
            label: 'Total',
            color: AppColors.accent,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 350.ms);
  }
}

class _AvailStat extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const _AvailStat(
      {required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 30,
      color: Theme.of(context).dividerColor,
      margin: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final BandMember member;
  final int index;

  const _MemberCard({required this.member, required this.index});

  Color _hexToColor(String hex) {
    final h = hex.replaceAll('#', '');
    return Color(int.parse('FF$h', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avatarColor = _hexToColor(member.avatarColor);

    return AppCard(
      padding: const EdgeInsets.all(16),
      onTap: () => context.push('/band/${member.id}/edit'),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 26,
            backgroundColor: avatarColor.withOpacity(0.2),
            child: Text(
              member.initials,
              style: TextStyle(
                color: avatarColor,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 14),
          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(member.name, style: theme.textTheme.titleSmall),
                if (member.instrument.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(member.instrument,
                      style: theme.textTheme.bodySmall),
                ],
                if (member.phone.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(Icons.phone_outlined,
                          size: 12,
                          color: theme.colorScheme.onSurfaceVariant),
                      const SizedBox(width: 4),
                      Text(member.phone,
                          style: theme.textTheme.bodySmall),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // Availability
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AvailabilityBadge(
                  availability: member.availability, compact: true),
              const SizedBox(height: 8),
              Icon(Icons.chevron_right_rounded,
                  size: 18, color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
        ],
      ),
    )
        .animate(delay: (index * 40).ms)
        .fadeIn(duration: 300.ms)
        .slideX(begin: 0.05, end: 0, duration: 300.ms, curve: Curves.easeOut);
  }
}
