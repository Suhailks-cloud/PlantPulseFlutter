import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/app_route_constants.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../auth/application/auth_provider.dart';
import '../../../plants/application/plants_provider.dart';
import '../../../plants/domain/plants_models.dart';
import '../../../plants/presentation/widgets/plant_profile_view.dart';
import '../../application/marketplace_provider.dart';
import '../../domain/marketplace_models.dart';

class ListingDetailScreen extends ConsumerWidget {
  const ListingDetailScreen({required this.listingId, super.key});

  final String listingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(listingDetailProvider(listingId));
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      body: state.when(
        data: (listing) {
          if (listing == null) {
            return const Center(child: Text('Listing not found'));
          }
          return _DetailBody(listing: listing);
        },
        loading: () => const LoadingView(),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.refresh(listingDetailProvider(listingId)),
        ),
      ),
    );
  }
}

class _DetailBody extends ConsumerStatefulWidget {
  final ListingModel listing;
  const _DetailBody({required this.listing});

  @override
  ConsumerState<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends ConsumerState<_DetailBody> {
  bool _isDeleting = false;

  Future<void> _deleteListing() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Remove Listing',
            style: TextStyle(
                fontWeight: FontWeight.bold, color: Color(0xFF0D4D33))),
        content: Text('Remove "${widget.listing.title}" from marketplace?'),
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
      setState(() => _isDeleting = true);
      try {
        await ref
            .read(marketplaceListingsProvider.notifier)
            .deleteListing(widget.listing.id);
        if (!mounted) return;
        context.go(RoutePaths.marketplaceHome);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Listing removed'),
            backgroundColor: Color(0xFF0D4D33),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } catch (e) {
        if (mounted) {
          setState(() => _isDeleting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to remove: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;

    // Fetch all plants to resolve the botanical profile for matching and display
    final allPlantsState = ref.watch(plantSearchProvider);

    final currentUser = ref.watch(authProvider).valueOrNull;
    final isMine = currentUser != null && listing.sellerId == currentUser.id;
    final sellerName = listing.sellerName ?? 'Seller';

    return CustomScrollView(
      slivers: [
        _buildAppBar(context, listing, isMine),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Title & price row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          listing.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0D4D33),
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.location_on_outlined,
                                size: 14, color: Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Text(
                              listing.location.isEmpty
                                  ? 'Location not set'
                                  : listing.location,
                              style: TextStyle(
                                  fontSize: 13, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Rs ${listing.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00B171),
                        ),
                      ),
                      _StatusChip(status: listing.status),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Full botanical profile same as identification in marketplace
              allPlantsState.when(
                data: (plants) {
                  final plant = _resolvePlantProfile(plants, listing);
                  if (plant == null) return _buildBasicBotanicalCard(listing);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PlantProfileView(plant: plant),
                      const SizedBox(height: 24),
                    ],
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFF00B171))),
                ),
                error: (_, __) => _buildBasicBotanicalCard(listing),
              ),

              // Description
              _SectionCard(
                title: 'About This Listing',
                child: Text(
                  listing.description.isEmpty
                      ? 'No description provided.'
                      : listing.description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Seller info card
              _SectionCard(
                title: 'Seller Information',
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor:
                          const Color(0xFF00B171).withValues(alpha: 0.12),
                      child: const Icon(Icons.person,
                          color: Color(0xFF00B171), size: 24),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isMine ? 'You (My Listing)' : 'Verified Seller',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0D4D33)),
                        ),
                        Text(isMine ? currentUser.username : sellerName,
                            style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade500,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00B171).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.verified,
                              size: 14, color: Color(0xFF00B171)),
                          SizedBox(width: 4),
                          Text('Trusted',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF00B171),
                                  fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Action buttons
              if (!isMine) ...[
                // Chat with Seller button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Use listingId as conversationId for direct chat
                      context.pushNamed(
                        RouteNames.conversation,
                        pathParameters: {'conversationId': listing.id},
                      );
                    },
                    icon: const Icon(Icons.chat_bubble_outline, size: 20),
                    label: const Text('Chat with Seller',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00B171),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () => _showBuyDialog(context, listing),
                    icon: const Icon(Icons.shopping_bag_outlined, size: 20),
                    label: const Text('Buy Now',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0D4D33),
                      side: const BorderSide(
                          color: Color(0xFF00B171), width: 1.5),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ] else ...[
                // Edit & Delete for my listings
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => context.pushNamed(
                          RouteNames.editListing,
                          pathParameters: {'listingId': listing.id},
                        ),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit Listing',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF0D4D33),
                          side: const BorderSide(
                              color: Color(0xFF00B171), width: 1.5),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isDeleting ? null : _deleteListing,
                        icon: _isDeleting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2),
                              )
                            : const Icon(Icons.delete_outline, size: 18),
                        label: Text(_isDeleting ? 'Removing...' : 'Remove',
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 60),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildBasicBotanicalCard(ListingModel listing) {
    return Column(
      children: [
        _BotanicalProfileCard(attributes: _getBotanicalInfo(listing)),
        const SizedBox(height: 24),
      ],
    );
  }

  List<Map<String, String>> _getBotanicalInfo(ListingModel listing) {
    final cat = listing.category.toLowerCase();
    final isIndoor = cat.contains('indoor');
    final isOutdoor = cat.contains('outdoor');
    final isSeed = cat.contains('seed');

    return [
      {
        'label': 'Light',
        'value': isIndoor
            ? 'Indirect Light'
            : isOutdoor
                ? 'Full Sun'
                : isSeed
                    ? 'Varies'
                    : 'Moderate',
        'icon': '*',
      },
      {
        'label': 'Watering',
        'value': isIndoor
            ? 'Weekly'
            : isOutdoor
                ? 'Daily'
                : isSeed
                    ? 'Keep Moist'
                    : 'As Needed',
        'icon': '~',
      },
      {
        'label': 'Category',
        'value': listing.category,
        'icon': '+',
      },
      {
        'label': 'Condition',
        'value': listing.status == 'AVAILABLE' ? 'Healthy' : listing.status,
        'icon': 'OK',
      },
    ];
  }

  PlantModel? _resolvePlantProfile(
      List<PlantModel> plants, ListingModel listing) {
    if (plants.isEmpty) return null;
    final plantId = listing.plantId;
    if (plantId != null && plantId.isNotEmpty) {
      for (final plant in plants) {
        if (plant.id == plantId) return plant;
      }
    }

    final title = listing.title.toLowerCase();
    for (final plant in plants) {
      final commonName = plant.commonName.toLowerCase();
      final name = plant.name.toLowerCase();
      if (commonName.isNotEmpty &&
          (title.contains(commonName) || commonName.contains(title))) {
        return plant;
      }
      if (name.isNotEmpty && (title.contains(name) || name.contains(title))) {
        return plant;
      }
    }
    return null;
  }

  SliverAppBar _buildAppBar(
      BuildContext context, ListingModel listing, bool isMine) {
    return SliverAppBar(
      expandedHeight: 340,
      pinned: true,
      backgroundColor: const Color(0xFF0D4D33),
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: GestureDetector(
          onTap: () => Navigator.of(context).maybePop(),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                color: Colors.white.withValues(alpha: 0.25),
                child:
                    const Icon(Icons.arrow_back, color: Colors.white, size: 22),
              ),
            ),
          ),
        ),
      ),
      actions: [
        if (isMine) ...[
          // Quick edit icon
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: GestureDetector(
              onTap: () => context.pushNamed(
                RouteNames.editListing,
                pathParameters: {'listingId': listing.id},
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    color: Colors.white.withValues(alpha: 0.25),
                    child: const Icon(Icons.edit_outlined,
                        color: Colors.white, size: 20),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: _buildHeroImage(listing.imageUrl),
      ),
    );
  }

  Widget _buildHeroImage(String? url) {
    if (url != null && url.isNotEmpty) {
      return Container(
        color: const Color(0xFF143022),
        child: Image.network(
          url,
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

  void _showBuyDialog(BuildContext context, ListingModel listing) {
    showDialog(
      context: context,
      builder: (_) => DeliveryDetailsDialog(listing: listing),
    );
  }
}

class _BotanicalProfileCard extends StatelessWidget {
  final List<Map<String, String>> attributes;
  const _BotanicalProfileCard({required this.attributes});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D4D33), Color(0xFF1A6B47)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D4D33).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.science_outlined, color: Colors.white70, size: 18),
              SizedBox(width: 8),
              Text(
                'Botanical Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            childAspectRatio: 2.8,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: attributes
                .map((attr) => _AttrCell(
                      icon: attr['icon']!,
                      label: attr['label']!,
                      value: attr['value']!,
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _AttrCell extends StatelessWidget {
  final String icon;
  final String label;
  final String value;
  const _AttrCell(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label,
                    style: const TextStyle(color: Colors.white60, fontSize: 9)),
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0D4D33),
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final isAvailable = status.toUpperCase() == 'AVAILABLE';
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isAvailable
            ? const Color(0xFF00B171).withValues(alpha: 0.12)
            : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        isAvailable ? 'Available' : status,
        style: TextStyle(
          color: isAvailable ? const Color(0xFF00B171) : Colors.grey.shade700,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
      ),
    );
  }
}

// ─── Delivery Details Dialog ───────────────────────────────────────────────

class DeliveryDetailsDialog extends ConsumerStatefulWidget {
  final ListingModel listing;
  const DeliveryDetailsDialog({required this.listing, super.key});

  @override
  ConsumerState<DeliveryDetailsDialog> createState() =>
      _DeliveryDetailsDialogState();
}

class _DeliveryDetailsDialogState extends ConsumerState<DeliveryDetailsDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _mobileCtrl = TextEditingController();
  final _houseCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _mobileCtrl.dispose();
    _houseCtrl.dispose();
    _areaCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _pincodeCtrl.dispose();
    super.dispose();
  }

  InputDecoration _dec(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade600, fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF00B171), size: 18),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF00B171), width: 1.5),
      ),
      filled: true,
      fillColor: const Color(0xFFF8FBF9),
    );
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final orderMessage = [
      'ORDER REQUEST',
      'Plant: ${widget.listing.title}',
      'Price: Rs ${widget.listing.price.toStringAsFixed(0)}',
      '',
      'BUYER DETAILS',
      'Name: ${_nameCtrl.text.trim()}',
      'Phone: ${_mobileCtrl.text.trim()}',
      '',
      'DELIVERY ADDRESS',
      'House/Flat: ${_houseCtrl.text.trim()}',
      'Area/Street: ${_areaCtrl.text.trim()}',
      'City: ${_cityCtrl.text.trim()}',
      'State: ${_stateCtrl.text.trim()}',
      'Pincode: ${_pincodeCtrl.text.trim()}',
    ].join('\n');

    try {
      await ref
          .read(conversationProvider(widget.listing.id).notifier)
          .sendMessage(widget.listing.id, orderMessage);
      ref.invalidate(inboxProvider);
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF00B171),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Order sent to the seller for "${widget.listing.title}"!',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send order: $error')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF00B171).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.local_shipping_outlined,
                              color: Color(0xFF00B171), size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Delivery Details',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0D4D33),
                                ),
                              ),
                              Text(
                                'Fill in your address to place order',
                                style:
                                    TextStyle(fontSize: 12, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.of(context).pop(),
                          child: Icon(Icons.close, color: Colors.grey.shade400),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Listing preview pill
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF7F0),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.eco,
                              color: Color(0xFF00B171), size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              widget.listing.title,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0D4D33)),
                            ),
                          ),
                          Text(
                            'Rs ${widget.listing.price.toStringAsFixed(0)}',
                            style: const TextStyle(
                                color: Color(0xFF00B171),
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 20),
                    // Form fields
                    const _FieldLabel('Full Name'),
                    TextFormField(
                        controller: _nameCtrl,
                        decoration:
                            _dec('Enter your full name', Icons.person_outline),
                        validator: _required),
                    const SizedBox(height: 14),
                    const _FieldLabel('Mobile Number'),
                    TextFormField(
                        controller: _mobileCtrl,
                        decoration: _dec(
                            '10-digit mobile number', Icons.phone_outlined),
                        keyboardType: TextInputType.phone,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Required';
                          }
                          if (v.trim().length < 10) return 'Invalid number';
                          return null;
                        }),
                    const SizedBox(height: 14),
                    const _FieldLabel('House / Flat No.'),
                    TextFormField(
                        controller: _houseCtrl,
                        decoration: _dec(
                            'House no., building name', Icons.home_outlined),
                        validator: _required),
                    const SizedBox(height: 14),
                    const _FieldLabel('Area / Street'),
                    TextFormField(
                        controller: _areaCtrl,
                        decoration: _dec(
                            'Colony, street, landmark', Icons.map_outlined),
                        validator: _required),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel('Town / City'),
                              TextFormField(
                                  controller: _cityCtrl,
                                  decoration: _dec(
                                      'City', Icons.location_city_outlined),
                                  validator: _required),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _FieldLabel('State'),
                              TextFormField(
                                  controller: _stateCtrl,
                                  decoration:
                                      _dec('State', Icons.flag_outlined),
                                  validator: _required),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _FieldLabel('Pincode'),
                    TextFormField(
                        controller: _pincodeCtrl,
                        decoration: _dec('6-digit pincode', Icons.pin_outlined),
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Required';
                          }
                          if (v.trim().length != 6) {
                            return 'Enter 6-digit pincode';
                          }
                          return null;
                        }),
                    const SizedBox(height: 28),
                    // Submit button
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _submitting ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00B171),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: _submitting
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2.5),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.shopping_bag_outlined, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'Place Order',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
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

class _FieldLabel extends StatelessWidget {
  final String label;
  const _FieldLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Color(0xFF0D4D33),
        ),
      ),
    );
  }
}
