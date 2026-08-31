import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/primary_button.dart';
import '../../application/marketplace_provider.dart';

class ContactSellerScreen extends ConsumerStatefulWidget {
  const ContactSellerScreen({required this.listingId, super.key});

  final String listingId;

  @override
  ConsumerState<ContactSellerScreen> createState() => _ContactSellerScreenState();
}

class _ContactSellerScreenState extends ConsumerState<ContactSellerScreen> {
  final _messageController = TextEditingController();
  bool _isSending = false;

  Future<void> _sendInquiry() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Message cannot be empty')));
      return;
    }
    setState(() => _isSending = true);
    try {
      await ref.read(conversationProvider(widget.listingId).notifier).sendMessage(widget.listingId, message);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Message sent')));
      _messageController.clear();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact Seller')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Send a message to the seller', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            TextField(
              controller: _messageController,
              minLines: 4,
              maxLines: 6,
              decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Write your message here'),
            ),
            const SizedBox(height: 24),
            PrimaryButton(onPressed: _sendInquiry, label: 'Send Message', isLoading: _isSending),
          ],
        ),
      ),
    );
  }
}
