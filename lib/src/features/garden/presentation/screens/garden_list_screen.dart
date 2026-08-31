import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../core/routes/app_route_constants.dart';
import '../../application/garden_provider.dart';
import '../../../plants/application/plants_provider.dart';

class GardenListScreen extends ConsumerWidget {
  const GardenListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gardenPlantsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('My Garden',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: const Color(0xFF0D4D33),
        actions: [
          IconButton(
            tooltip: 'Identify plant',
            onPressed: () => context.push(RoutePaths.identifyPlant),
            icon: const Icon(Icons.camera_alt_outlined),
          ),
          IconButton(
            tooltip: 'Care schedule',
            onPressed: () => context.push(RoutePaths.careSchedule),
            icon: const Icon(Icons.checklist_outlined),
          ),
          IconButton(
            tooltip: 'Care calendar',
            onPressed: () => context.push(RoutePaths.gardenCalendar),
            icon: const Icon(Icons.calendar_month_outlined),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF2F7F4),
                    Color(0xFFEBF3EF),
                    Color(0xFFE4EDE9),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: -50,
            right: -50,
            width: 250,
            height: 250,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00B171).withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: 50,
            left: -100,
            width: 300,
            height: 300,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF88D49E).withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned.fill(
            child: state.when(
              data: (plants) {
                if (plants.isEmpty) {
                  return _EmptyGardenView();
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(24),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 360,
                    mainAxisSpacing: 24,
                    crossAxisSpacing: 24,
                    childAspectRatio: 0.75,
                  ),
                  itemCount: plants.length,
                  itemBuilder: (context, index) {
                    final plant = plants[index];
                    return _PlantCard(plant: plant);
                  },
                );
              },
              loading: () => const LoadingView(),
              error: (error, stack) => ErrorView(
                message: error.toString(),
                onRetry: () => ref.refresh(gardenPlantsProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyGardenView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xFF00B171).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child:
                  Icon(Icons.spa_outlined, size: 80, color: Colors.green[300]),
            ),
            const SizedBox(height: 24),
            Text('Your garden is empty',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF0D4D33))),
            const SizedBox(height: 8),
            Text(
              'Identify a plant using the camera icon above\nto add it to your garden.',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => context.push(RoutePaths.identifyPlant),
              icon: const Icon(Icons.camera_alt_outlined),
              label: const Text('Identify a Plant'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00B171),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlantCard extends ConsumerStatefulWidget {
  final dynamic plant; // UserPlantModel
  const _PlantCard({required this.plant});

  @override
  ConsumerState<_PlantCard> createState() => _PlantCardState();
}

class _PlantCardState extends ConsumerState<_PlantCard> {
  bool _isHovered = false;
  bool _isRemoving = false;

  Future<void> _removePlant() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Remove Plant',
            style: TextStyle(
                fontWeight: FontWeight.bold, color: Color(0xFF0D4D33))),
        content: Text('Remove "${widget.plant.nickname}" from your garden?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(() => _isRemoving = true);
      try {
        await ref
            .read(gardenPlantsProvider.notifier)
            .deletePlant(widget.plant.id);
      } catch (e) {
        await ref.read(gardenPlantsProvider.notifier).refresh();
      } finally {
        if (mounted) setState(() => _isRemoving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final plant = widget.plant;
    final plantProfile = plant.plantId != null
        ? ref.watch(plantProfileProvider(plant.plantId!))
        : null;

    final scientificName = plantProfile?.maybeWhen(
          data: (data) => data?.scientificName,
          orElse: () => null,
        ) ??
        '';

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.025 : 1.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: _isHovered
                  ? const Color(0xFF00B171).withValues(alpha: 0.4)
                  : Colors.white.withValues(alpha: 0.4),
              width: 1.5,
            ),
            boxShadow: [
              if (_isHovered)
                BoxShadow(
                  color: const Color(0xFF00B171).withValues(alpha: 0.12),
                  blurRadius: 16,
                  spreadRadius: 1,
                  offset: const Offset(0, 4),
                )
              else
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                color: _isHovered
                    ? Colors.white.withValues(alpha: 0.8)
                    : Colors.white.withValues(alpha: 0.6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Full plant image
                    Expanded(
                      flex: 5,
                      child: Stack(
                        children: [
                          SizedBox.expand(
                            child: (plant.imageUrl == null ||
                                    plant.imageUrl!.isEmpty)
                                ? Container(
                                    color: const Color(0xFFE8F6F0),
                                    child: const Center(
                                      child: Icon(Icons.spa,
                                          color: Color(0xFF00B171), size: 64),
                                    ),
                                  )
                                : Container(
                                    color: const Color(0xFF143022),
                                    child: Image.network(
                                      plant.imageUrl!,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, __, ___) => Container(
                                        color: const Color(0xFFE8F6F0),
                                        child: const Center(
                                          child: Icon(Icons.spa,
                                              color: Color(0xFF00B171),
                                              size: 64),
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                          // Remove button top-right
                          Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                              onTap: _isRemoving ? null : _removePlant,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade600
                                      .withValues(alpha: 0.85),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: _isRemoving
                                    ? const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2),
                                      )
                                    : const Icon(Icons.delete_outline,
                                        color: Colors.white, size: 16),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Info area
                    Expanded(
                      flex: 4,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plant.nickname,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0D4D33),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              scientificName.isNotEmpty
                                  ? scientificName
                                  : 'Botanical Species',
                              style: TextStyle(
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                                color: Colors.grey.shade600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => context.pushNamed(
                                      RouteNames.userPlantDetail,
                                      pathParameters: {'plantId': plant.id},
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF0D4D33),
                                      side: const BorderSide(
                                          color: Color(0xFF00B171), width: 1.5),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                    ),
                                    child: const Text('Profile',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      context.pushNamed(
                                        RouteNames.createListing,
                                        queryParameters: {
                                          'title': plant.nickname,
                                          'description':
                                              'Selling my healthy ${plant.nickname}. Well cared for!',
                                          'category': 'Indoor Plant',
                                          'imageUrl': plant.imageUrl ?? '',
                                          'plantId': plant.plantId ?? '',
                                        },
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF00B171),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10),
                                    ),
                                    child: const Text('Sell',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12)),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
