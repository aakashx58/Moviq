import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/notifications/domain/entities/app_notification.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/shell/presentation/pages/main_shell_page.dart';
import '../../features/shipments/presentation/models/create_shipment_args.dart';
import '../../features/shipments/presentation/pages/create_shipment_page.dart';
import '../../features/shipments/presentation/pages/shipment_detail_page.dart';
import '../constants/route_constants.dart';

/// Central named-route table for Moviq.
abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final arguments = settings.arguments;

    switch (settings.name) {
      case Routes.login:
        return _page(const LoginPage(), settings);
      case Routes.register:
        return _page(const RegisterPage(), settings);
      case Routes.shell:
        return _page(const MainShellPage(), settings);
      case Routes.profile:
        return _page(const ProfilePage(), settings);
      case Routes.notifications:
        return _page(
          NotificationsPage(
            notifications:
                arguments is List<AppNotification> ? arguments : const [],
          ),
          settings,
        );
      case Routes.createShipment:
        return _page(
          CreateShipmentPage(
            args: arguments is CreateShipmentArgs
                ? arguments
                : const CreateShipmentArgs(),
          ),
          settings,
        );
      case Routes.shipmentDetail:
        return _page(
          ShipmentDetailPage(
            shipmentId: arguments is String ? arguments : '',
          ),
          settings,
        );
      case Routes.onboarding:
      default:
        return _page(const OnboardingPage(), settings);
    }
  }

  static MaterialPageRoute<dynamic> _page(
    Widget child,
    RouteSettings settings,
  ) {
    return MaterialPageRoute<dynamic>(
      builder: (_) => child,
      settings: settings,
    );
  }
}
