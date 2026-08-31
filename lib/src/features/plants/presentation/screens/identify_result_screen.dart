import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/app_route_constants.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../application/plants_provider.dart';
import '../widgets/plant_profile_view.dart';

class IdentifyResultScreen extends ConsumerWidget {
  const IdentifyResultScreen({required this.resultId, super.key});

  final String resultId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(plantProfileProvider(resultId));
    
    return Scaffold(
      appBar: AppBar(title: const Text('Identification Result')),
      body: profileState.when(
        data: (plant) {
          if (plant == null) {
            return const Center(child: Text('Result unavailable.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (plant.imageUrl.isNotEmpty)
                Container(
                  height: 250,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF143022),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Image.network(
                      plant.imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.broken_image, size: 64, color: Colors.white60),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          plant.commonName,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D4D33),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          plant.scientificName,
                          style: TextStyle(
                            fontSize: 16,
                            fontStyle: FontStyle.italic,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              PlantProfileView(plant: plant),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Add to My Garden',
                onPressed: () {
                  // In a real app, this would show a dialog to set nickname
                  context.push(RoutePaths.garden);
                },
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => context.pushNamed(RouteNames.plantProfile, pathParameters: {'plantId': plant.id}),
                child: const Text('View Full Plant Profile'),
              ),
            ],
          );
        },
        loading: () => const LoadingView(),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.refresh(plantProfileProvider(resultId)),
        ),
      ),
    );
  }
}
