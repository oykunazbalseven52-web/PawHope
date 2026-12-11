import 'package:material_ui/material_ui.dart';

import '../../state/app_state_scope.dart';
import '../../widgets/navigation/paw_bottom_nav_bar.dart';
import '../cart/support_cart_screen.dart';
import '../explore/explore_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';
import '../shelters/shelters_screen.dart';

/// Tab indexes used across the app.
class AppTab {
  AppTab._();

  static const int home = 0;
  static const int explore = 1;
  static const int shelters = 2;
  static const int cart = 3;
  static const int profile = 4;
}

/// Hosts the five main tabs. [IndexedStack] keeps every tab alive, so
/// scroll positions and filters survive tab switches.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const _items = [
    NavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    NavItem(
      icon: Icons.search_rounded,
      activeIcon: Icons.manage_search_rounded,
      label: 'Explore',
    ),
    NavItem(
      icon: Icons.house_siding_outlined,
      activeIcon: Icons.house_siding_rounded,
      label: 'Shelters',
    ),
    NavItem(
      icon: Icons.volunteer_activism_outlined,
      activeIcon: Icons.volunteer_activism_rounded,
      label: 'Cart',
    ),
    NavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final index = state.selectedTab;

    return PopScope(
      // Back on a non-home tab returns to Home instead of closing the app.
      canPop: index == AppTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) state.selectTab(AppTab.home);
      },
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: index,
          children: const [
            HomeScreen(),
            ExploreScreen(),
            SheltersScreen(),
            SupportCartScreen(),
            ProfileScreen(),
          ],
        ),
        bottomNavigationBar: PawBottomNavBar(
          items: _items,
          currentIndex: index,
          onTap: state.selectTab,
          badgeIndex: AppTab.cart,
          badgeCount: state.cartItemCount,
        ),
      ),
    );
  }
}
