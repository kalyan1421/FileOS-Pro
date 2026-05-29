import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/presentation/screens/admin_screen.dart';
import '../../features/auth/presentation/providers/auth_notifier.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/phone_otp_screen.dart';
import '../../features/budget/presentation/screens/budget_screen.dart';
import '../../features/budget/presentation/screens/petty_cash_screen.dart';
import '../../features/budget/presentation/screens/purchase_order_screen.dart';
import '../../features/budget/presentation/screens/vendor_screen.dart';
import '../../features/callsheets/presentation/screens/callsheet_preview_screen.dart';
import '../../features/callsheets/presentation/screens/callsheets_screen.dart';
import '../../features/callsheets/presentation/screens/create_callsheet_screen.dart';
import '../../features/callsheets/presentation/screens/dpr_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/departments/presentation/screens/dept_detail_screen.dart';
import '../../features/departments/presentation/screens/departments_screen.dart';
import '../../features/distribution/presentation/screens/distribution_screen.dart';
import '../../features/documents/presentation/screens/documents_screen.dart';
import '../../features/locations/presentation/screens/locations_screen.dart';
import '../../features/revenue/presentation/screens/box_office_screen.dart';
import '../../features/revenue/presentation/screens/investor_portal_screen.dart';
import '../../features/revenue/presentation/screens/revenue_deals_screen.dart';
import '../../features/revenue/presentation/screens/revenue_screen.dart';
import '../../features/schedule/presentation/screens/schedule_screen.dart';
import '../../features/shell/presentation/shell_screen.dart';
import '../../features/talent/presentation/screens/talent_screen.dart';
import 'route_names.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = _RouterRefreshNotifier(ref);

  return GoRouter(
    initialLocation: RoutePaths.dashboard,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: notifier,
    redirect: (context, state) {
      final auth = ref.read(authNotifierProvider);
      final loc = state.matchedLocation;
      final onAuth = loc.startsWith('/auth');

      if (auth.initializing) return null;
      if (!auth.isAuthenticated && !onAuth) return RoutePaths.login;
      if (auth.isAuthenticated && onAuth) return RoutePaths.dashboard;
      return null;
    },
    routes: [
      // Auth
      GoRoute(
        path: RoutePaths.login,
        name: RouteNames.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.otp,
        name: RouteNames.otp,
        builder: (_, state) =>
            PhoneOtpScreen(phone: (state.extra as String?) ?? ''),
      ),

      // Main shell
      ShellRoute(
        builder: (_, __, child) => ShellScreen(child: child),
        routes: [
          GoRoute(
            path: RoutePaths.dashboard,
            name: RouteNames.dashboard,
            builder: (_, __) => const DashboardScreen(),
          ),
          GoRoute(
            path: RoutePaths.budget,
            name: RouteNames.budget,
            builder: (_, __) => const BudgetScreen(),
            routes: [
              GoRoute(
                path: 'po',
                builder: (_, __) => const PurchaseOrderScreen(),
              ),
              GoRoute(
                path: 'petty-cash',
                builder: (_, __) => const PettyCashScreen(),
              ),
              GoRoute(
                path: 'vendors',
                builder: (_, __) => const VendorScreen(),
              ),
            ],
          ),
          GoRoute(
            path: RoutePaths.revenue,
            name: RouteNames.revenue,
            builder: (_, __) => const RevenueScreen(),
            routes: [
              GoRoute(
                path: 'deals',
                builder: (_, __) => const RevenueDealsScreen(),
              ),
              GoRoute(
                path: 'box-office',
                builder: (_, __) => const BoxOfficeScreen(),
              ),
            ],
          ),
          GoRoute(
            path: RoutePaths.schedule,
            name: RouteNames.schedule,
            builder: (_, __) => const ScheduleScreen(),
          ),
          GoRoute(
            path: RoutePaths.callsheets,
            name: RouteNames.callsheets,
            builder: (_, __) => const CallSheetsScreen(),
            routes: [
              GoRoute(
                path: 'create',
                builder: (_, __) => const CreateCallSheetScreen(),
              ),
              GoRoute(
                path: 'dpr',
                builder: (_, __) => const DprScreen(),
              ),
              GoRoute(
                path: ':id/preview',
                builder: (_, state) => CallSheetPreviewScreen(
                  id: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: RoutePaths.departments,
            name: RouteNames.departments,
            builder: (_, __) => const DepartmentsScreen(),
            routes: [
              GoRoute(
                path: ':code',
                builder: (_, state) =>
                    DeptDetailScreen(code: state.pathParameters['code']!),
              ),
            ],
          ),
          GoRoute(
            path: RoutePaths.talent,
            name: RouteNames.talent,
            builder: (_, __) => const TalentScreen(),
          ),
          GoRoute(
            path: RoutePaths.locations,
            name: RouteNames.locations,
            builder: (_, __) => const LocationsScreen(),
          ),
          GoRoute(
            path: RoutePaths.distribution,
            name: RouteNames.distribution,
            builder: (_, __) => const DistributionScreen(),
          ),
          GoRoute(
            path: RoutePaths.documents,
            name: RouteNames.documents,
            builder: (_, __) => const DocumentsScreen(),
          ),
          GoRoute(
            path: RoutePaths.admin,
            name: RouteNames.admin,
            builder: (_, __) => const AdminScreen(),
          ),
        ],
      ),

      // Investor portal — outside the main shell (no sidebar / topbar)
      GoRoute(
        path: RoutePaths.investorDashboard,
        name: RouteNames.investorDashboard,
        builder: (_, __) => const InvestorPortalScreen(),
      ),
    ],
  );
});

/// Bridges Riverpod auth state changes into GoRouter's refresh mechanism.
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen(authNotifierProvider, (_, __) => notifyListeners());
  }
}
