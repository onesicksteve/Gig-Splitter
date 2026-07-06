import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/dashboard/presentation/dashboard_screen.dart';
import '../../features/calendar/presentation/calendar_screen.dart';
import '../../features/gigs/presentation/gigs_screen.dart';
import '../../features/gigs/presentation/gig_detail_screen.dart';
import '../../features/gigs/presentation/gig_form_screen.dart';
import '../../features/band/presentation/band_screen.dart';
import '../../features/band/presentation/member_form_screen.dart';
import '../../features/money/presentation/money_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../shell/main_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/dashboard',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/dashboard',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: DashboardScreen(),
          ),
        ),
        GoRoute(
          path: '/calendar',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: CalendarScreen(),
          ),
        ),
        GoRoute(
          path: '/gigs',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: GigsScreen(),
          ),
        ),
        GoRoute(
          path: '/band',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: BandScreen(),
          ),
        ),
        GoRoute(
          path: '/money',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: MoneyScreen(),
          ),
        ),
      ],
    ),

    // Full-screen routes (outside shell)
    // Keep the specific /gigs/new route before /gigs/:id so GoRouter
    // does not treat "new" as a gig id. This fixes the Add Gig button.
    GoRoute(
      path: '/gigs/new',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return GigFormScreen(initialDate: extra?['date'] as DateTime?);
      },
    ),
    GoRoute(
      path: '/gigs/:id/edit',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => GigFormScreen(
        gigId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/gigs/:id',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => GigDetailScreen(
        gigId: state.pathParameters['id']!,
      ),
    ),
    GoRoute(
      path: '/band/new',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const MemberFormScreen(),
    ),
    GoRoute(
      path: '/band/:id/edit',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => MemberFormScreen(
        memberId: state.pathParameters['id'],
      ),
    ),
    GoRoute(
      path: '/search',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const SearchScreen(),
    ),
  ],
);
