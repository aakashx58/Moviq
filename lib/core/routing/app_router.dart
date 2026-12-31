import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/explore/presentation/pages/services_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/shell/presentation/pages/main_shell_page.dart';
import '../../features/shipments/presentation/models/create_shipment_args.dart';
import '../../features/shipments/presentation/pages/create_shipment_page.dart';
import '../../features/shipments/presentation/pages/shipment_detail_page.dart';
import '../constants/route_constants.dart';

/// go_router configuration for Moviq.
final GoRouter appRouter = GoRouter(
  initialLocation: Routes.onboarding,
  routes: <RouteBase>[
    GoRoute(
      path: Routes.onboarding,
      builder: (context, state) => const OnboardingPage(),
    ),
    GoRoute(path: Routes.login, builder: (context, state) => const LoginPage()),
    GoRoute(
      path: Routes.register,
      builder: (context, state) => const RegisterPage(),
    ),
    GoRoute(
      path: Routes.shell,
      builder: (context, state) => const MainShellPage(),
    ),
    GoRoute(
      path: Routes.profile,
      builder: (context, state) => const ProfilePage(),
    ),
    GoRoute(
      path: Routes.notifications,
      builder: (context, state) => const NotificationsPage(),
    ),
    GoRoute(
      path: Routes.services,
      builder: (context, state) => const ServicesPage(),
    ),
    GoRoute(
      path: Routes.createShipment,
      builder: (context, state) {
        final args = state.extra as CreateShipmentArgs?;
        return CreateShipmentPage(args: args ?? const CreateShipmentArgs());
      },
    ),
    GoRoute(
      path: '${Routes.shipmentDetail}/:shipmentId',
      builder: (context, state) {
        return ShipmentDetailPage(
          shipmentId: state.pathParameters['shipmentId']!,
        );
      },
    ),
  ],
);
