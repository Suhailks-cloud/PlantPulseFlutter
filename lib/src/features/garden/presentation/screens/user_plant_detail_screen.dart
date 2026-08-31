import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/routes/app_route_constants.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../application/garden_provider.dart';
import '../../../plants/application/plants_provider.dart';
import '../../../plants/presentation/widgets/plant_profile_view.dart';

class UserPlantDetailScreen extends ConsumerStatefulWidget {
  const UserPlantDetailScreen({required this.plantId, super.key});

  final String plantId;

  @override
  ConsumerState<UserPlantDetailScreen> createState() =>
      _UserPlantDetailScreenState();
}

class _UserPlantDetailScreenState extends ConsumerState<UserPlantDetailScreen> {
  bool _isRemoving = false;

  Future<void> _removePlant(String gardenPlantId, String nickname) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Remove Plant',
            style: TextStyle(
                fontWeight: FontWeight.bold, color: Color(0xFF0D4D33))),
        content: Text('Remove "$nickname" from your garden?'),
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
            .deletePlant(gardenPlantId);
        if (!mounted) return;
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$nickname removed from garden'),
            backgroundColor: const Color(0xFF0D4D33),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } catch (e) {
        if (mounted) {
          setState(() => _isRemoving = false);
          context.go(RoutePaths.garden);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gardenPlantDetailProvider(widget.plantId));

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      body: state.when(
        data: (plant) {
          if (plant == null) {
            return const Center(child: Text('Plant not found.'));
          }

          // Also fetch the botanical profile if plantId is set
          final botanicalState = plant.plantId != null
              ? ref.watch(plantProfileProvider(plant.plantId!))
              : null;

          return Stack(
            children: [
              // Background gradient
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
              // Main scrollable content
              CustomScrollView(
                slivers: [
                  // Hero image sliver app bar
                  SliverAppBar(
                    expandedHeight: 320,
                    pinned: true,
                    backgroundColor: const Color(0xFF0D4D33),
                    foregroundColor: Colors.white,
                    leading: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: GestureDetector(
                        onTap: () => context.pop(),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              color: Colors.white.withValues(alpha: 0.25),
                              child: const Icon(Icons.arrow_back,
                                  color: Colors.white, size: 22),
                            ),
                          ),
                        ),
                      ),
                    ),
                    actions: [
                      // Remove plant button
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: GestureDetector(
                          onTap: _isRemoving
                              ? null
                              : () => _removePlant(plant.id, plant.nickname),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                color:
                                    Colors.red.shade600.withValues(alpha: 0.75),
                                child: _isRemoving
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2),
                                      )
                                    : const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.delete_outline,
                                              color: Colors.white, size: 16),
                                          SizedBox(width: 4),
                                          Text('Remove',
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold)),
                                        ],
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                    flexibleSpace: FlexibleSpaceBar(
                      background: _buildHeroImage(plant.imageUrl),
                    ),
                  ),
                  // Content
                  SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // Plant name + date
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    plant.nickname,
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0D4D33),
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  // Scientific name from botanical profile
                                  botanicalState?.maybeWhen(
                                        data: (bp) => bp != null &&
                                                bp.scientificName.isNotEmpty
                                            ? Text(
                                                bp.scientificName,
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  fontStyle: FontStyle.italic,
                                                  color: Colors.grey.shade600,
                                                ),
                                              )
                                            : const SizedBox.shrink(),
                                        orElse: () => const SizedBox.shrink(),
                                      ) ??
                                      const SizedBox.shrink(),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00B171)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.calendar_today_outlined,
                                      size: 13, color: Color(0xFF00B171)),
                                  const SizedBox(width: 4),
                                  Text(
                                    DateFormat('MMM d, y')
                                        .format(plant.dateAdded),
                                    style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF00B171),
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        // Notes section if available
                        if (plant.notes.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(Icons.sticky_note_2_outlined,
                                        color: Color(0xFF00B171), size: 18),
                                    SizedBox(width: 8),
                                    Text('Notes',
                                        style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF0D4D33))),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(plant.notes,
                                    style: TextStyle(
                                        color: Colors.grey.shade700,
                                        height: 1.5)),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 24),

                        // Full botanical profile if available
                        if (botanicalState != null)
                          botanicalState.when(
                            data: (bp) => bp != null
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      PlantProfileView(plant: bp),
                                    ],
                                  )
                                : const SizedBox.shrink(),
                            loading: () => const Center(
                                child: CircularProgressIndicator(
                                    color: Color(0xFF00B171))),
                            error: (_, __) => const SizedBox.shrink(),
                          ),

                        const SizedBox(height: 24),

                        // Actions row
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    context.push(RoutePaths.gardenCalendar),
                                icon: const Icon(Icons.calendar_month_outlined,
                                    size: 18),
                                label: const Text('Care Calendar'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF0D4D33),
                                  side: const BorderSide(
                                      color: Color(0xFF00B171), width: 1.5),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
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
                                icon: const Icon(Icons.sell_outlined, size: 18),
                                label: const Text('Sell Plant'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF00B171),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 60),
                      ]),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
        loading: () => const LoadingView(),
        error: (error, stack) => Scaffold(
          appBar: AppBar(title: const Text('Plant Details')),
          body: ErrorView(
            message: error.toString(),
            onRetry: () =>
                ref.refresh(gardenPlantDetailProvider(widget.plantId)),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroImage(String? imageUrl) {
    if (imageUrl != null && imageUrl.isNotEmpty) {
      return Container(
        color: const Color(0xFF143022),
        child: Image.network(
          imageUrl,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _buildPlaceholder(),
        ),
      );
    }
    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D4D33), Color(0xFF00B171)],
        ),
      ),
      child: const Center(
        child: Icon(Icons.eco, size: 80, color: Colors.white38),
      ),
    );
  }
}
