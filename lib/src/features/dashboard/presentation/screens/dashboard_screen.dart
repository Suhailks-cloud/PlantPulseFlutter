import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/app_route_constants.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../application/dashboard_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: dashboardState.when(
        data: (summary) => Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.count(
            crossAxisCount: MediaQuery.of(context).size.width > 800 ? 4 : 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _DashboardCard(
                title: 'Plants',
                value: summary.totalPlants.toString(),
                icon: Icons.spa_outlined,
                onTap: () => context.go(RoutePaths.garden),
              ),
              _DashboardCard(
                title: 'Tasks',
                value: summary.upcomingTasks.toString(),
                icon: Icons.checklist_outlined,
                onTap: () => context.go(RoutePaths.careSchedule),
              ),
              _DashboardCard(
                title: 'Messages',
                value: summary.activeConversations.toString(),
                icon: Icons.chat_bubble_outline,
                onTap: () => context.go(RoutePaths.inbox),
              ),

              _DashboardCard(
                title: 'Listings',
                value: summary.marketplaceListings.toString(),
                icon: Icons.storefront_outlined,
                onTap: () => context.go(RoutePaths.marketplaceHome),
              ),
            ],
          ),
        ),
        loading: () => const LoadingView(),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.refresh(dashboardProvider),
        ),
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  const _DashboardCard(
      {required this.title,
      required this.value,
      required this.icon,
      required this.onTap});

  final String title;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon),
              const SizedBox(height: 12),
              Text(title, style: Theme.of(context).textTheme.labelLarge),
              const Spacer(),
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
            ],
          ),
        ),
      ),
    );
  }
}
