import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../garden/application/garden_provider.dart';
import '../../application/plants_provider.dart';
import '../widgets/plant_profile_view.dart';

class PlantProfileScreen extends ConsumerStatefulWidget {
  const PlantProfileScreen({required this.plantId, super.key});

  final String plantId;

  @override
  ConsumerState<PlantProfileScreen> createState() => _PlantProfileScreenState();
}

class _PlantProfileScreenState extends ConsumerState<PlantProfileScreen> {
  bool _isAdding = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(plantProfileProvider(widget.plantId));
    final gardenState = ref.watch(gardenPlantsProvider);

    final isAdded = gardenState.maybeWhen(
      data: (plants) => plants.any((p) => p.plantId == widget.plantId),
      orElse: () => false,
    );

    return Scaffold(
      extendBody: true,
      appBar: AppBar(title: const Text('Plant Profile')),
      body: state.when(
        data: (plant) {
          if (plant == null) {
            return const Center(child: Text('Plant not found'));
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
                        child: Icon(Icons.broken_image,
                            size: 64, color: Colors.white60),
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
                  _StatusChip(
                    label: plant.isIndoor ? 'Indoor' : 'Outdoor',
                    icon: plant.isIndoor ? Icons.home : Icons.wb_sunny,
                    color: const Color(0xFF00B171),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              PlantProfileView(plant: plant),
              const SizedBox(height: 100),
            ],
          );
        },
        loading: () => const LoadingView(),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.refresh(plantProfileProvider(widget.plantId)),
        ),
      ),
      bottomNavigationBar: state.maybeWhen(
        data: (plant) {
          if (plant == null) return null;
          return ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.45),
                  border: Border(
                    top: BorderSide(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: SafeArea(
                  child: _AddtoGardenButton(
                    isAdded: isAdded,
                    isLoading: _isAdding,
                    onPressed: () async {
                      setState(() => _isAdding = true);
                      try {
                        await ref.read(gardenPlantsProvider.notifier).addPlant(
                              plantId: plant.id,
                              nickname: plant.commonName,
                              imageUrl: plant.imageUrl,
                            );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text('${plant.commonName} added to My Garden!'),
                            behavior: SnackBarBehavior.floating,
                            backgroundColor: const Color(0xFF0D4D33),
                          ),
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Failed to add: $e')),
                        );
                      } finally {
                        if (mounted) setState(() => _isAdding = false);
                      }
                    },
                  ),
                ),
              ),
            ),
          );
        },
        orElse: () => null,
      ),
    );
  }
}

class _AddtoGardenButton extends StatefulWidget {
  final bool isAdded;
  final VoidCallback onPressed;
  final bool isLoading;

  const _AddtoGardenButton({
    required this.isAdded,
    required this.onPressed,
    required this.isLoading,
  });

  @override
  State<_AddtoGardenButton> createState() => _AddtoGardenButtonState();
}

class _AddtoGardenButtonState extends State<_AddtoGardenButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isAdded = widget.isAdded;

    final baseBgColor = isAdded
        ? Colors.green.withValues(alpha: 0.15)
        : const Color(0xFF00B171);
    final hoverBgColor = isAdded
        ? Colors.green.withValues(alpha: 0.25)
        : const Color(0xFF00965E);

    final borderColor = isAdded
        ? Colors.green.withValues(alpha: 0.4)
        : Colors.white.withValues(alpha: 0.2);
    final hoverBorderColor = isAdded
        ? Colors.green.withValues(alpha: 0.6)
        : const Color(0xFF00B171).withValues(alpha: 0.5);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: widget.isLoading
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: (widget.isLoading || isAdded) ? null : widget.onPressed,
        child: AnimatedScale(
          scale: _isHovered && !widget.isLoading && !isAdded ? 1.04 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            decoration: BoxDecoration(
              color: _isHovered ? hoverBgColor : baseBgColor,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: _isHovered ? hoverBorderColor : borderColor,
                width: 1.5,
              ),
              boxShadow: [
                if (!isAdded && _isHovered)
                  BoxShadow(
                    color: const Color(0xFF00B171).withValues(alpha: 0.4),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  )
                else if (!isAdded)
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                else ...[
                  Icon(
                    isAdded ? Icons.check_circle : Icons.add_circle_outline,
                    color: isAdded ? Colors.green[800] : Colors.white,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    isAdded ? 'Added to Garden' : 'Add to My Garden',
                    style: TextStyle(
                      color: isAdded ? Colors.green[900] : Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _StatusChip(
      {required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16, color: color),
      label: Text(label,
          style: TextStyle(color: color, fontWeight: FontWeight.bold)),
      backgroundColor: color.withValues(alpha: 0.1),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}
