import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/dashboard/dashboard_screen.dart';
import 'features/groups/create_group_screen.dart';
import 'features/groups/group_details_screen.dart';
import 'features/groups/groups_list_screen.dart';
import 'features/payments/payment_tracker_screen.dart';
import 'features/draws/draw_screen.dart';
import 'features/history/history_screen.dart';
import 'features/reports/reports_screen.dart';
import 'features/profile/profile_screen.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/main_scaffold.dart';
import 'core/services/local_data_service.dart';

/// Global instance initialized before the app starts.
late final LocalDataService localDataServiceInstance;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize persistent local storage
  localDataServiceInstance = LocalDataService();
  await localDataServiceInstance.init();

  runApp(
    const ProviderScope(
      child: ChitApp(),
    ),
  );
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => MainScaffold(child: child),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/groups',
          builder: (context, state) => const GroupsListScreen(),
        ),
        GoRoute(
          path: '/reports',
          builder: (context, state) => const ReportsScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/create_group',
      builder: (context, state) => const CreateGroupScreen(),
    ),
    GoRoute(
      path: '/group/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return GroupDetailsScreen(groupId: id);
      },
    ),
    GoRoute(
      path: '/payment/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return PaymentTrackerScreen(groupId: id);
      },
    ),
    GoRoute(
      path: '/draw/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return DrawScreen(groupId: id);
      },
    ),
    GoRoute(
      path: '/history/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return HistoryScreen(groupId: id);
      },
    ),
  ],
);

class ChitApp extends StatelessWidget {
  const ChitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Chit App',
      theme: ThemeData(
        scaffoldBackgroundColor: AppTheme.background,
        colorScheme: ColorScheme.fromSeed(seedColor: AppTheme.primaryContainer),
        useMaterial3: true,
      ),
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
