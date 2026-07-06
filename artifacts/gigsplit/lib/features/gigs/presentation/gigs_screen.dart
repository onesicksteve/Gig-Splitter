import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../providers/gig_provider.dart';
import '../data/gig_model.dart';
import 'widgets/gig_card.dart';

class GigsScreen extends StatefulWidget {
  const GigsScreen({super.key});

  @override
  State<GigsScreen> createState() => _GigsScreenState();
}

class _GigsScreenState extends State<GigsScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _searchController;
  late final TabController _tabController;
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _tabController = TabController(length: 5, vsync: this);
    _tabController.addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    final provider = context.read<GigProvider>();
    final filters = [null, GigStatus.confirmed, GigStatus.awaiting,
        GigStatus.cancelled, GigStatus.paid];
    provider.setStatusFilter(filters[_tabController.index]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final gigs = context.watch<GigProvider>();

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: NestedScrollView(
        physics: const BouncingScrollPhysics(),
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            pinned: true,
            floating: true,
            snap: true,
            forceElevated: innerBoxIsScrolled,
            backgroundColor:
                isDark ? AppColors.darkBackground : AppColors.lightBackground,
            title: _showSearch
                ? TextField(
                    controller: _searchController,
                    autofocus: true,
                    onChanged: gigs.setSearchQuery,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search venues, contacts…',
                      border: InputBorder.none,
                      hintStyle: theme.textTheme.bodyLarge,
                      contentPadding: EdgeInsets.zero,
                    ),
                  )
                : Text('Gigs', style: theme.textTheme.headlineSmall),
            actions: [
              IconButton(
                onPressed: () {
                  setState(() => _showSearch = !_showSearch);
                  if (!_showSearch) {
                    _searchController.clear();
                    gigs.setSearchQuery('');
                  }
                },
                icon: Icon(_showSearch ? Icons.close : Icons.search_rounded),
                tooltip: 'Search',
              ),
              PopupMenuButton<SortOrder>(
                icon: const Icon(Icons.sort_rounded),
                tooltip: 'Sort',
                onSelected: gigs.setSortOrder,
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: SortOrder.dateAsc,
                    child: Text('Date (earliest first)'),
                  ),
                  const PopupMenuItem(
                    value: SortOrder.dateDesc,
                    child: Text('Date (latest first)'),
                  ),
                  const PopupMenuItem(
                    value: SortOrder.feeDesc,
                    child: Text('Fee (highest first)'),
                  ),
                  const PopupMenuItem(
                    value: SortOrder.venueAsc,
                    child: Text('Venue (A–Z)'),
                  ),
                ],
              ),
              const SizedBox(width: 8),
            ],
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              labelColor: AppColors.accent,
              unselectedLabelColor: isDark
                  ? AppColors.darkTextTertiary
                  : AppColors.lightTextTertiary,
              indicatorColor: AppColors.accent,
              indicatorWeight: 2,
              labelStyle: theme.textTheme.labelMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
              unselectedLabelStyle: theme.textTheme.labelMedium,
              dividerColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              tabs: const [
                Tab(text: 'All'),
                Tab(text: 'Confirmed'),
                Tab(text: 'Awaiting'),
                Tab(text: 'Cancelled'),
                Tab(text: 'Paid'),
              ],
            ),
          ),
        ],
        body: _GigsList(gigs: gigs),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/gigs/new'),
        icon: const Icon(Icons.add),
        label: const Text('Add Gig'),
      ).animate().slideY(begin: 1, end: 0, duration: 300.ms, curve: Curves.easeOut),
    );
  }
}

class _GigsList extends StatelessWidget {
  final GigProvider gigs;
  const _GigsList({required this.gigs});

  @override
  Widget build(BuildContext context) {
    final filtered = gigs.filteredGigs;

    if (filtered.isEmpty) {
      return EmptyState(
        icon: Icons.music_note_outlined,
        title: 'No gigs found',
        subtitle: gigs.searchQuery.isNotEmpty || gigs.statusFilter != null
            ? 'Try adjusting your filters'
            : 'Add your first gig to get started',
        actionLabel: 'Add Gig',
        onAction: () => context.push('/gigs/new'),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) => GigCard(
        gig: filtered[index],
        index: index,
      ),
    );
  }
}
