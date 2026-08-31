import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/app_route_constants.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../application/garden_provider.dart';

class CareScheduleScreen extends ConsumerWidget {
  const CareScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gardenCareTasksProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Care Schedule'),
        actions: [
          IconButton(
            tooltip: 'Open calendar',
            onPressed: () => context.push(RoutePaths.gardenCalendar),
            icon: const Icon(Icons.calendar_month_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RoutePaths.gardenCalendar),
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
      body: state.when(
        data: (tasks) {
          if (tasks.isEmpty) {
            return const Center(
                child: Text(
                    'No care tasks yet. Add plants to your garden first.'));
          }
          return RefreshIndicator(
            onRefresh: () =>
                ref.read(gardenCareTasksProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final task = tasks[index];
                return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  child: ListTile(
                    title: Text(task.title),
                    subtitle: Text(
                        '${task.nextDue?.toLocal().toString().split(' ').first ?? 'No date'} | ${task.frequency} days'),
                    trailing: IconButton(
                      tooltip: 'Mark done',
                      icon: const Icon(Icons.check_circle_outline),
                      onPressed: () async {
                        await ref
                            .read(gardenCareTasksProvider.notifier)
                            .completeTask(task);
                      },
                    ),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const LoadingView(),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.refresh(gardenCareTasksProvider),
        ),
      ),
    );
  }
}
