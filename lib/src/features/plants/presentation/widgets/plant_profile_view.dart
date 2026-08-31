import 'package:flutter/material.dart';
import '../../domain/plants_models.dart';

class PlantProfileView extends StatelessWidget {
  final PlantModel plant;

  const PlantProfileView({required this.plant, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section 1: Plant Specifications ─────────────────────────────────
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
          child: Row(
            children: [
              Icon(Icons.tune, color: Color(0xFF00B171), size: 22),
              SizedBox(width: 8),
              Text(
                'Plant Specifications',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0D4D33),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _SpecCard(
                label: 'LIGHT',
                value: plant.lightNeeds.isNotEmpty
                    ? plant.lightNeeds
                    : 'Indirect Light',
              ),
              _SpecCard(
                label: 'WATER',
                value:
                    plant.waterNeeds.isNotEmpty ? plant.waterNeeds : 'Weekly',
              ),
              _SpecCard(
                label: 'SOIL',
                value: plant.soilNeeds.isNotEmpty
                    ? plant.soilNeeds
                    : 'Well-draining mix',
              ),
              _SpecCard(
                label: 'TYPE',
                value:
                    plant.plantType.isNotEmpty ? plant.plantType : 'Houseplant',
              ),
              _SpecCard(
                label: 'TOXICITY',
                value: plant.isPoisonous ? 'Toxic' : 'Non-Toxic',
                isToxicity: true,
                isToxic: plant.isPoisonous,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // ── Section 2: Care Tips & Propagation Advice (Responsive Row/Column)
        LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final useRow = width > 600;

            final careTipsWidget = _CareTipsCard(plant: plant);
            final propagationWidget = _PropagationCard(plant: plant);

            if (useRow) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: careTipsWidget),
                  const SizedBox(width: 16),
                  Expanded(child: propagationWidget),
                ],
              );
            } else {
              return Column(
                children: [
                  careTipsWidget,
                  const SizedBox(height: 16),
                  propagationWidget,
                ],
              );
            }
          },
        ),
      ],
    );
  }
}

// ── SpecCard Widget (Individual specifications card) ───────────────────────
class _SpecCard extends StatelessWidget {
  final String label;
  final String value;
  final bool isToxicity;
  final bool isToxic;

  const _SpecCard({
    required this.label,
    required this.value,
    this.isToxicity = false,
    this.isToxic = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDarkRed = isToxicity && isToxic;
    final cardBgColor =
        isDarkRed ? const Color(0xFF3F1919) : const Color(0xFF143022);
    final labelColor =
        isDarkRed ? const Color(0xFFE5A5A5) : const Color(0xFF5BA484);

    return Container(
      width: 155,
      height: 110,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              color: labelColor,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                height: 1.25,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ── CareTipsCard Widget ────────────────────────────────────────────────────
class _CareTipsCard extends StatelessWidget {
  final PlantModel plant;

  const _CareTipsCard({required this.plant});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF143022),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.favorite_border, color: Color(0xFF00B171), size: 18),
              SizedBox(width: 10),
              Text(
                'Care Tips',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildBulletItem(
            'Cleaning',
            plant.cleaningTips.isNotEmpty
                ? plant.cleaningTips
                : 'Wipe leaves with a damp cloth occasionally.',
          ),
          const SizedBox(height: 14),
          _buildBulletItem(
            'Humidity',
            plant.humidityNeeds.isNotEmpty
                ? plant.humidityNeeds
                : 'Average household humidity is fine.',
          ),
          const SizedBox(height: 14),
          _buildBulletItem(
            'Feeding',
            plant.fertilizerTips.isNotEmpty
                ? plant.fertilizerTips
                : 'Rarely needed, fertilize once in spring.',
          ),
        ],
      ),
    );
  }

  Widget _buildBulletItem(String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '✓ ',
          style: TextStyle(
            color: Color(0xFF00B171),
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF00B171),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── PropagationCard Widget ─────────────────────────────────────────────────
class _PropagationCard extends StatelessWidget {
  final PlantModel plant;

  const _PropagationCard({required this.plant});

  @override
  Widget build(BuildContext context) {
    final expertTip = plant.careTips.isNotEmpty
        ? plant.careTips
        : 'Propagating in late spring or early summer yields the fastest results due to active growth hormones.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF143022),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.content_cut, color: Color(0xFF00B171), size: 18),
              SizedBox(width: 10),
              Text(
                'Propagation Advice',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.05),
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Methods',
                  style: TextStyle(
                    color: Color(0xFF00B171),
                    fontWeight: FontWeight.bold,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  plant.propagationMethods.isNotEmpty
                      ? plant.propagationMethods
                      : 'Stem cuttings, division.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 2),
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Color(0xFF005EAD),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.info,
                  color: Colors.white,
                  size: 11,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  expertTip,
                  style: const TextStyle(
                    color: Color(0xFFA5D4BC),
                    fontSize: 12.5,
                    fontStyle: FontStyle.italic,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
