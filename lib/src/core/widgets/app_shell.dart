import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/application/auth_provider.dart';
import '../routes/app_route_constants.dart';

class AppShell extends ConsumerWidget {
  const AppShell({required this.child, super.key});

  final Widget child;

  int _currentIndex(BuildContext context) {
    final location = GoRouter.of(context).location;
    if (location.startsWith(RoutePaths.inbox) ||
        location.startsWith(RoutePaths.conversation)) {
      return 5;
    }
    if (location.startsWith(RoutePaths.marketplaceHome) ||
        location.startsWith(RoutePaths.listingDetail) ||
        location.startsWith(RoutePaths.createListing) ||
        location.startsWith(RoutePaths.editListing) ||
        location.startsWith(RoutePaths.contactSeller)) {
      return 4;
    }
    if (location.startsWith(RoutePaths.gardenCalendar)) {
      return 3;
    }
    if (location.startsWith(RoutePaths.garden)) {
      return 2;
    }
    if (location.startsWith(RoutePaths.identifyPlant)) {
      return 1;
    }
    return 0;
  }

  void _onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(RoutePaths.dashboard);
        break;
      case 1:
        context.go(RoutePaths.identifyPlant);
        break;
      case 2:
        context.go(RoutePaths.garden);
        break;
      case 3:
        context.go(RoutePaths.gardenCalendar);
        break;
      case 4:
        context.go(RoutePaths.marketplaceHome);
        break;
      case 5:
        context.go(RoutePaths.inbox);
        break;
      default:
        context.go(RoutePaths.dashboard);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = _currentIndex(context);
    final location = GoRouter.of(context).location;
    final canNavigateBack = location != RoutePaths.dashboard;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _ShellTopBar(
              canNavigateBack: canNavigateBack,
              onBack: () {
                final router = GoRouter.of(context);
                if (router.canPop()) {
                  router.pop();
                } else {
                  context.go(RoutePaths.dashboard);
                }
              },
              onLogout: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) {
                  context.go(RoutePaths.login);
                }
              },
            ),
            Expanded(child: child),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) => _onItemTapped(context, index),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Dashboard'),
          BottomNavigationBarItem(
              icon: Icon(Icons.center_focus_strong_outlined),
              activeIcon: Icon(Icons.center_focus_strong),
              label: 'Identify'),
          BottomNavigationBarItem(
              icon: Icon(Icons.spa_outlined),
              activeIcon: Icon(Icons.spa),
              label: 'My Garden'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today),
              label: 'Calendar'),
          BottomNavigationBarItem(
              icon: Icon(Icons.storefront_outlined),
              activeIcon: Icon(Icons.storefront),
              label: 'Marketplace'),
          BottomNavigationBarItem(
              icon: Icon(Icons.forum_outlined),
              activeIcon: Icon(Icons.forum),
              label: 'Messages'),
        ],
      ),
    );
  }
}

class _ShellTopBar extends StatelessWidget {
  const _ShellTopBar({
    required this.canNavigateBack,
    required this.onBack,
    required this.onLogout,
  });

  final bool canNavigateBack;
  final VoidCallback onBack;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 1,
      child: SizedBox(
        height: 52,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Back',
                onPressed: canNavigateBack ? onBack : null,
                icon: const Icon(Icons.arrow_back),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Logout',
                onPressed: onLogout,
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
