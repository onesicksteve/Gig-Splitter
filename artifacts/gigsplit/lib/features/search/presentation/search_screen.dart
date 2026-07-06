import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/extensions/currency_extensions.dart';
import '../../../core/extensions/date_extensions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../providers/gig_provider.dart';
import '../../../providers/band_provider.dart';
import '../../gigs/data/gig_model.dart';
import '../../band/data/member_model.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() => _query = _controller.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final gigProvider = context.watch<GigProvider>();
    final bandProvider = context.watch<BandProvider>();

    // Filter gigs
    final gigResults = _query.isEmpty
        ? <Gig>[]
        : gigProvider.allGigs.where((g) {
            return g.venue.toLowerCase().contains(_query) ||
                g.address.toLowerCase().contains(_query) ||
                g.contactName.toLowerCase().contains(_query) ||
                g.contactPhone.contains(_query) ||
                g.contactEmail.toLowerCase().contains(_query) ||
                g.notes.toLowerCase().contains(_query) ||
                g.setList.toLowerCase().contains(_query);
          }).toList()
          ..sort((a, b) => a.date.compareTo(b.date));

    // Filter members
    final memberResults = _query.isEmpty
        ? <BandMember>[]
        : bandProvider.allMembers.where((m) {
            return m.name.toLowerCase().contains(_query) ||
                m.instrument.toLowerCase().contains(_query) ||
                m.phone.contains(_query) ||
                m.email.toLowerCase().contains(_query);
          }).toList();

    final hasResults =
        gigResults.isNotEmpty || memberResults.isNotEmpty;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: TextField(
          controller: _controller,
          autofocus: true,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.lightTextPrimary,
          ),
          decoration: InputDecoration(
            hintText: 'Search gigs, venues, contacts…',
            border: InputBorder.none,
            hintStyle: theme.textTheme.bodyLarge,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => _controller.clear(),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: _query.isEmpty
          ? _EmptySearch()
          : !hasResults
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.search_off_rounded,
                          size: 48, color: AppColors.darkTextTertiary),
                      const SizedBox(height: 16),
                      Text('No results for "$_query"',
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text('Try a different search term',
                          style: theme.textTheme.bodyMedium),
                    ],
                  ).animate().fadeIn(duration: 250.ms),
                )
              : ListView(
                  padding:
                      const EdgeInsets.fromLTRB(20, 12, 20, 100),
                  children: [
                    // Gig results
                    if (gigResults.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            const Icon(Icons.music_note_outlined,
                                size: 16),
                            const SizedBox(width: 6),
                            Text(
                              'Gigs (${gigResults.length})',
                              style: theme.textTheme.titleSmall,
                            ),
                          ],
                        ),
                      ),
                      ...gigResults.take(15).toList().asMap().entries.map((e) {
                        final idx = e.key;
                        final g = e.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AppCard(
                            padding: const EdgeInsets.all(16),
                            onTap: () =>
                                context.push('/gigs/${g.id}'),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.accent
                                        .withOpacity(0.12),
                                    borderRadius:
                                        BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                      Icons.music_note_rounded,
                                      color: AppColors.accent,
                                      size: 22),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(g.venue,
                                          style:
                                              theme.textTheme.titleSmall),
                                      const SizedBox(height: 4),
                                      Text(
                                        g.date.shortDate,
                                        style:
                                            theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.end,
                                  children: [
                                    Text(g.fee.gbpSmart,
                                        style:
                                            theme.textTheme.labelMedium),
                                    const SizedBox(height: 4),
                                    GigStatusBadge(
                                        status: g.status, compact: true),
                                  ],
                                ),
                              ],
                            ),
                          )
                              .animate(delay: (idx * 30).ms)
                              .fadeIn(duration: 250.ms),
                        );
                      }),
                      const SizedBox(height: 20),
                    ],

                    // Member results
                    if (memberResults.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            const Icon(Icons.group_outlined,
                                size: 16),
                            const SizedBox(width: 6),
                            Text(
                              'Band Members (${memberResults.length})',
                              style: theme.textTheme.titleSmall,
                            ),
                          ],
                        ),
                      ),
                      ...memberResults.asMap().entries.map((e) {
                        final idx = e.key;
                        final m = e.value;
                        final color =
                            _hexToColor(m.avatarColor);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: AppCard(
                            padding: const EdgeInsets.all(16),
                            onTap: () =>
                                context.push('/band/${m.id}/edit'),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 22,
                                  backgroundColor:
                                      color.withOpacity(0.2),
                                  child: Text(m.initials,
                                      style: TextStyle(
                                          color: color,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14)),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(m.name,
                                          style:
                                              theme.textTheme.titleSmall),
                                      if (m.instrument.isNotEmpty)
                                        Text(m.instrument,
                                            style:
                                                theme.textTheme.bodySmall),
                                    ],
                                  ),
                                ),
                                AvailabilityBadge(
                                    availability: m.availability,
                                    compact: true),
                              ],
                            ),
                          )
                              .animate(delay: (idx * 30).ms)
                              .fadeIn(duration: 250.ms),
                        );
                      }),
                    ],
                  ],
                ),
    );
  }

  Color _hexToColor(String hex) {
    final h = hex.replaceAll('#', '');
    return Color(int.parse('FF$h', radix: 16));
  }
}

class _EmptySearch extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hints = [
      ('Venue name', Icons.location_city_outlined),
      ('Contact name', Icons.person_outline_rounded),
      ('Phone number', Icons.phone_outlined),
      ('Date', Icons.calendar_today_outlined),
      ('Set list', Icons.queue_music_outlined),
      ('Notes', Icons.notes_outlined),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Center(
          child: Column(
            children: [
              Icon(Icons.search_rounded,
                  size: 52,
                  color:
                      theme.colorScheme.onSurfaceVariant.withOpacity(0.4)),
              const SizedBox(height: 16),
              Text('Search everything',
                  style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text('Find gigs, venues, contacts, notes and more',
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center),
            ],
          ),
        ).animate().fadeIn(duration: 350.ms),
        const SizedBox(height: 32),
        Text('You can search by', style: theme.textTheme.labelLarge),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: hints.map((h) {
            final (label, icon) = h;
            return Chip(
              avatar: Icon(icon, size: 16),
              label: Text(label),
            );
          }).toList(),
        ).animate(delay: 100.ms).fadeIn(duration: 300.ms),
      ],
    );
  }
}
