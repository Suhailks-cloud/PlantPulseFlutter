import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routes/app_route_constants.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../auth/application/auth_provider.dart';
import '../../application/marketplace_provider.dart';
import '../../domain/marketplace_models.dart';

class MarketplaceHomeScreen extends ConsumerStatefulWidget {
  const MarketplaceHomeScreen({super.key});

  @override
  ConsumerState<MarketplaceHomeScreen> createState() =>
      _MarketplaceHomeScreenState();
}

class _MarketplaceHomeScreenState extends ConsumerState<MarketplaceHomeScreen> {
  String _activeCategory = 'All';
  bool _showMyListings = false;

  static const _categories = [
    'All',
    'Indoor Plant',
    'Outdoor Plant',
    'Seeds',
    'Tools',
    'Fertilizer',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(marketplaceListingsProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      body: Stack(
        children: [
          // Background gradient
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFEAF3EC),
                    Color(0xFFF4F7F4),
                    Color(0xFFECF3EF),
                  ],
                ),
              ),
            ),
          ),
          // Top decorative blobs
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF2ECC71).withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            top: 60,
            left: -80,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF00B171).withValues(alpha: 0.06),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 4),
                _buildCategoryBar(),
                const SizedBox(height: 8),
                Expanded(
                  child: state.when(
                    data: (listings) => _buildBody(listings),
                    loading: () => const LoadingView(),
                    error: (error, stack) => ErrorView(
                      message: error.toString(),
                      onRetry: () => ref.refresh(marketplaceListingsProvider),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Plant Marketplace',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0D4D33),
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Discover & sell plants near you',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Sell Anything button
          _SellButton(onTap: () => context.go(RoutePaths.createListing)),
          const SizedBox(width: 8),
          // Inbox icon
          _IconBtn(
            icon: Icons.inbox_outlined,
            onTap: () => context.go(RoutePaths.inbox),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBar() {
    final currentUser = ref.watch(authProvider).valueOrNull;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            final enabled = currentUser != null;
            return GestureDetector(
              onTap: enabled
                  ? () => setState(() => _showMyListings = !_showMyListings)
                  : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: _showMyListings
                      ? const Color(0xFF0B6B49)
                      : Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _showMyListings
                        ? const Color(0xFF0B6B49)
                        : Colors.grey.shade300,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.person_pin_circle_outlined,
                      size: 16,
                      color:
                          _showMyListings ? Colors.white : Colors.grey.shade700,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'My Listings',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: _showMyListings
                            ? Colors.white
                            : Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final categoryIndex = index - 1;
          final cat = _categories[categoryIndex];
          final isActive = _activeCategory == cat;
          return GestureDetector(
            onTap: () => setState(() => _activeCategory = cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isActive
                    ? const Color(0xFF00B171)
                    : Colors.white.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color:
                      isActive ? const Color(0xFF00B171) : Colors.grey.shade300,
                ),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: const Color(0xFF00B171).withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        )
                      ]
                    : [],
              ),
              child: Text(
                cat,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                  color: isActive ? Colors.white : Colors.grey.shade700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(List<ListingModel> listings) {
    final currentUser = ref.watch(authProvider).valueOrNull;
    final categoryFiltered = _activeCategory == 'All'
        ? listings
        : listings.where((l) => l.category == _activeCategory).toList();
    final filtered = _showMyListings && currentUser != null
        ? categoryFiltered
            .where((listing) => listing.sellerId == currentUser.id)
            .toList()
        : categoryFiltered;

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.store_mall_directory_outlined,
                size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              _showMyListings
                  ? 'You have no listings here'
                  : 'No listings in this category',
              style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 100),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 360,
        crossAxisSpacing: 24,
        mainAxisSpacing: 24,
        childAspectRatio: 0.75,
      ),
      itemCount: filtered.length,
      itemBuilder: (context, index) => _ListingCard(listing: filtered[index]),
    );
  }
}

class _SellButton extends StatefulWidget {
  final VoidCallback onTap;
  const _SellButton({required this.onTap});

  @override
  State<_SellButton> createState() => _SellButtonState();
}

class _SellButtonState extends State<_SellButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _hovered
                  ? [const Color(0xFF00C97F), const Color(0xFF00A060)]
                  : [const Color(0xFF00B171), const Color(0xFF009060)],
            ),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00B171)
                    .withValues(alpha: _hovered ? 0.5 : 0.3),
                blurRadius: _hovered ? 16 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_circle_outline, color: Colors.white, size: 18),
              SizedBox(width: 6),
              Text(
                'Sell Anything',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 22, color: const Color(0xFF0D4D33)),
      ),
    );
  }
}

class _ListingCard extends ConsumerStatefulWidget {
  final ListingModel listing;
  const _ListingCard({required this.listing});

  @override
  ConsumerState<_ListingCard> createState() => _ListingCardState();
}

class _ListingCardState extends ConsumerState<_ListingCard> {
  bool _hovered = false;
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
      } catch (e) {
        if (mounted) {
          setState(() => _isDeleting = false);
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Failed: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    final currentUser = ref.watch(authProvider).valueOrNull;
    final isMine = currentUser != null && listing.sellerId == currentUser.id;
    final sellerName = listing.sellerName ?? 'Seller';

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => context.go(RoutePaths.listingDetailLocation(listing.id)),
        child: AnimatedScale(
          scale: _hovered ? 1.03 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: _hovered
                    ? const Color(0xFF00B171).withValues(alpha: 0.4)
                    : Colors.white.withValues(alpha: 0.4),
                width: 1.5,
              ),
              boxShadow: [
                if (_hovered)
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
                  color: _hovered
                      ? Colors.white.withValues(alpha: 0.8)
                      : Colors.white.withValues(alpha: 0.6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Full image area
                      Expanded(
                        flex: 5,
                        child: Stack(
                          children: [
                            SizedBox.expand(
                              child: _buildImage(listing.imageUrl),
                            ),
                            // Status badge
                            Positioned(
                              top: 8,
                              left: 8,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: listing.status.toUpperCase() ==
                                          'AVAILABLE'
                                      ? const Color(0xFF00B171)
                                      : Colors.grey.shade500,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  listing.status.toUpperCase() == 'AVAILABLE'
                                      ? 'Available'
                                      : listing.status,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                            // Owner action buttons (top-right)
                            if (isMine)
                              Positioned(
                                top: 6,
                                right: 6,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Edit
                                    GestureDetector(
                                      onTap: () => context.go(
                                          RoutePaths.editListingLocation(
                                              listing.id)),
                                      child: Container(
                                        padding: const EdgeInsets.all(5),
                                        margin: const EdgeInsets.only(right: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.85),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: const Icon(Icons.edit_outlined,
                                            size: 13, color: Color(0xFF0D4D33)),
                                      ),
                                    ),
                                    // Delete
                                    GestureDetector(
                                      onTap:
                                          _isDeleting ? null : _deleteListing,
                                      child: Container(
                                        padding: const EdgeInsets.all(5),
                                        decoration: BoxDecoration(
                                          color: Colors.red.shade600
                                              .withValues(alpha: 0.85),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: _isDeleting
                                            ? const SizedBox(
                                                width: 13,
                                                height: 13,
                                                child:
                                                    CircularProgressIndicator(
                                                        color: Colors.white,
                                                        strokeWidth: 2))
                                            : const Icon(Icons.delete_outline,
                                                size: 13, color: Colors.white),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      // Info area
                      Expanded(
                        flex: 4,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                listing.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0D4D33),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  const Icon(Icons.currency_rupee,
                                      size: 13, color: Color(0xFF00B171)),
                                  Text(
                                    listing.price.toStringAsFixed(0),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF00B171),
                                    ),
                                  ),
                                ],
                              ),
                              if (listing.location.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Icon(Icons.location_on_outlined,
                                        size: 10, color: Colors.grey.shade500),
                                    const SizedBox(width: 2),
                                    Expanded(
                                      child: Text(
                                        listing.location,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade500),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Icon(Icons.person_outline,
                                      size: 11, color: Colors.grey.shade500),
                                  const SizedBox(width: 3),
                                  Expanded(
                                    child: Text(
                                      isMine ? 'You' : sellerName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              if (!isMine)
                                Row(
                                  children: [
                                    Expanded(
                                      child: _CardButton(
                                        label: 'Details',
                                        outlined: true,
                                        onTap: () => context.go(
                                            RoutePaths.listingDetailLocation(
                                                listing.id)),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    // Chat icon button
                                    GestureDetector(
                                      onTap: () => context.go(
                                          RoutePaths.conversationLocation(
                                              listing.id)),
                                      child: Container(
                                        height: 30,
                                        width: 30,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF00B171)
                                              .withValues(alpha: 0.12),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                              color: const Color(0xFF00B171)),
                                        ),
                                        child: const Icon(
                                            Icons.chat_bubble_outline,
                                            size: 14,
                                            color: Color(0xFF00B171)),
                                      ),
                                    ),
                                  ],
                                )
                              else
                                Row(
                                  children: [
                                    Expanded(
                                      child: _CardButton(
                                        label: 'Edit',
                                        outlined: true,
                                        onTap: () => context.go(
                                            RoutePaths.editListingLocation(
                                                listing.id)),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: _CardButton(
                                        label: 'Remove',
                                        outlined: false,
                                        isRed: true,
                                        onTap: _deleteListing,
                                      ),
                                    ),
                                  ],
                                ),
                              const SizedBox(height: 4),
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
      ),
    );
  }

  Widget _buildImage(String? url) {
    if (url != null && url.isNotEmpty) {
      return Container(
        color: const Color(0xFF143022),
        child: Image.network(
          url,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _PlaceholderImage(),
        ),
      );
    }
    return _PlaceholderImage();
  }
}

class _PlaceholderImage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8F5EE),
      child: const Center(
        child: Icon(Icons.eco_outlined, size: 48, color: Color(0xFF00B171)),
      ),
    );
  }
}

class _CardButton extends StatelessWidget {
  final String label;
  final bool outlined;
  final bool isRed;
  final VoidCallback onTap;
  const _CardButton(
      {required this.label,
      required this.outlined,
      required this.onTap,
      this.isRed = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: outlined
              ? Colors.transparent
              : isRed
                  ? Colors.red.shade600
                  : const Color(0xFF00B171),
          borderRadius: BorderRadius.circular(8),
          border: outlined
              ? Border.all(
                  color: isRed ? Colors.red.shade400 : const Color(0xFF00B171))
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: outlined
                ? (isRed ? Colors.red.shade600 : const Color(0xFF00B171))
                : Colors.white,
          ),
        ),
      ),
    );
  }
}
