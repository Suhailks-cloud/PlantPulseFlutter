import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/providers/repository_providers.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/routes/app_route_constants.dart';
import '../../application/marketplace_provider.dart';

class EditListingScreen extends ConsumerStatefulWidget {
  const EditListingScreen({required this.listingId, super.key});

  final String listingId;

  @override
  ConsumerState<EditListingScreen> createState() => _EditListingScreenState();
}

class _EditListingScreenState extends ConsumerState<EditListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  bool _isLoading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(marketplaceRepositoryProvider).updateListing(widget.listingId, {
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'price': double.parse(_priceController.text.trim()),
      });
      await ref.read(listingDetailProvider(widget.listingId).notifier).refresh(widget.listingId);
      if (!mounted) return;
      context.go(RoutePaths.listingDetailLocation(widget.listingId));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(listingDetailProvider(widget.listingId));

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Listing')),
      body: state.when(
        data: (listing) {
          if (listing == null) {
            return const Center(child: Text('Listing not found'));
          }
          // Pre-fill controllers once if they are currently empty
          if (_titleController.text.isEmpty &&
              _descriptionController.text.isEmpty &&
              _priceController.text.isEmpty) {
            _titleController.text = listing.title;
            _descriptionController.text = listing.description;
            _priceController.text = listing.price.toStringAsFixed(0);
          }
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Listing title'),
                    validator: (value) => value?.isEmpty == true ? 'Title is required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'Description'),
                    minLines: 3,
                    maxLines: 5,
                    validator: (value) => value?.isEmpty == true ? 'Description is required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _priceController,
                    decoration: const InputDecoration(labelText: 'Price'),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value?.isEmpty == true) return 'Price is required';
                      if (double.tryParse(value!) == null) return 'Enter a valid number';
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(onPressed: _submit, label: 'Save Changes', isLoading: _isLoading),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFF00B171)),
        ),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
