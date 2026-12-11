import 'package:material_ui/material_ui.dart';

import '../screens/not_found/not_found_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/product_detail/product_detail_screen.dart';
import '../screens/shell/main_shell.dart';
import '../screens/shelter_detail/shelter_detail_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/success/support_success_screen.dart';
import '../screens/owner/owner_login_screen.dart';
import '../screens/owner/owner_dashboard_screen.dart';
import '../screens/owner/need_editor_screen.dart';
import 'transitions.dart';

/// Arguments for the product detail route when the caller also wants a
/// Hero animation from its own image (each list uses its own tag).
class ProductDetailArgs {
  const ProductDetailArgs({required this.productId, required this.heroTag});

  final String productId;
  final String heroTag;
}

/// Route names and the route factory used by [MaterialApp.onGenerateRoute].
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String productDetail = '/product';
  static const String shelterDetail = '/shelter';
  static const String success = '/success';
  static const String ownerLogin = '/owner/login';
  static const String ownerDashboard = '/owner';
  static const String needEditor = '/owner/need';

  /// Builds a route from its name. Screens that need data receive an id
  /// through [RouteSettings.arguments] (route arguments).
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    switch (settings.name) {
      case ownerLogin:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const OwnerLoginScreen(),
        );
      case ownerDashboard:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const OwnerDashboardScreen(),
        );
      case needEditor:
        if (args == null || args is String) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => NeedEditorScreen(productId: args as String?),
          );
        }
      case splash:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      case onboarding:
        return AppTransitions.fade(
          const OnboardingScreen(),
          settings: settings,
        );
      case home:
        return AppTransitions.fade(const MainShell(), settings: settings);
      case productDetail:
        if (args is String) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => ProductDetailScreen(productId: args),
          );
        }
        if (args is ProductDetailArgs) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => ProductDetailScreen(
              productId: args.productId,
              heroTag: args.heroTag,
            ),
          );
        }
      case shelterDetail:
        if (args is String) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => ShelterDetailScreen(shelterId: args),
          );
        }
      case success:
        if (args is String) {
          return AppTransitions.scaleFade(
            SupportSuccessScreen(transactionId: args),
            settings: settings,
          );
        }
    }
    return MaterialPageRoute(
      settings: settings,
      builder: (_) => const NotFoundScreen(),
    );
  }
}
