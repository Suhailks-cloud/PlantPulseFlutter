import 'dart:convert';

import 'package:hive/hive.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../../core/local/token_storage.dart';
import '../../auth/domain/auth_models.dart';
import '../domain/marketplace_models.dart';
import '../domain/marketplace_repository.dart';

class MarketplaceRepositoryImpl implements MarketplaceRepository {
  MarketplaceRepositoryImpl({required this.tokenStorage})
      : _listingsBox = Hive.box<ListingModel>('listings'),
        _messagesBox = Hive.box<MessageModel>('messages'),
        _accountsBox = Hive.box('auth_accounts');

  final TokenStorage tokenStorage;
  final Box<ListingModel> _listingsBox;
  final Box<MessageModel> _messagesBox;
  final Box _accountsBox;

  @override
  Future<List<ListingModel>> fetchListings({bool forceRefresh = false}) async {
    return _listingsBox.values.map(_withSellerName).toList();
  }

  @override
  Future<ListingModel> fetchListingDetail(String listingId) async {
    final listing = _listingsBox.get(listingId);
    if (listing == null) {
      throw Exception('Listing not found');
    }
    return _withSellerName(listing);
  }

  @override
  Future<ListingModel> createListing(Map<String, dynamic> payload) async {
    final currentUser = await _currentUser();
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final listing = ListingModel(
      id: id,
      title: payload['title'] ?? '',
      description: payload['description'] ?? '',
      imageUrl: payload['imageUrl'],
      price: (payload['price'] as num?)?.toDouble() ?? 0.0,
      location: payload['location'] ?? '',
      sellerId: currentUser.id,
      category: payload['category'] ?? 'OTHER',
      status: 'AVAILABLE',
      plantId: payload['plantId'],
    );
    await _listingsBox.put(id, listing);
    return _withSellerName(listing);
  }

  @override
  Future<ListingModel> updateListing(
      String listingId, Map<String, dynamic> payload) async {
    final listing = _listingsBox.get(listingId);
    if (listing != null) {
      await _ensureOwnsListing(listing);
      final updated = ListingModel(
        id: listing.id,
        title: payload['title'] ?? listing.title,
        description: payload['description'] ?? listing.description,
        price: (payload['price'] as num?)?.toDouble() ?? listing.price,
        location: payload['location'] ?? listing.location,
        sellerId: listing.sellerId,
        category: payload['category'] ?? listing.category,
        status: payload['status'] ?? listing.status,
        imageUrl: payload['imageUrl'] ?? listing.imageUrl,
        plantId: payload['plantId'] ?? listing.plantId,
      );
      await _listingsBox.put(listingId, updated);
      return _withSellerName(updated);
    }
    throw Exception('Listing not found');
  }

  @override
  Future<void> deleteListing(String listingId) async {
    final listing = _listingsBox.get(listingId);
    if (listing == null) {
      throw ApiException('Listing not found');
    }
    await _ensureOwnsListing(listing);
    await _listingsBox.delete(listingId);
  }

  @override
  Future<List<ConversationSummaryModel>> fetchInbox(
      {bool forceRefresh = false}) async {
    final currentUser = await _currentUser();
    final messages = _messagesBox.values
        .where((message) => _messageBelongsToUser(message, currentUser.id))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    final summaries = <String, ConversationSummaryModel>{};

    for (var msg in messages) {
      final convId = msg.conversationId ?? msg.senderId;

      final listing = _listingsBox.get(convId);
      final listingTitle = listing?.title ?? 'Plant Conversation';
      final otherPartyId = msg.senderId == currentUser.id
          ? msg.recipientId ?? listing?.sellerId
          : msg.senderId;
      final otherPartyName = otherPartyId == null
          ? 'Marketplace user'
          : _usernameForUserId(otherPartyId);

      if (!summaries.containsKey(convId)) {
        summaries[convId] = ConversationSummaryModel(
          id: convId,
          listingTitle: listingTitle,
          otherPartyName: otherPartyName,
          lastMessage: msg.content,
          lastUpdated: msg.timestamp,
        );
      } else {
        final existing = summaries[convId]!;
        if (msg.timestamp.isAfter(existing.lastUpdated)) {
          summaries[convId] = ConversationSummaryModel(
            id: convId,
            listingTitle: listingTitle,
            otherPartyName: otherPartyName,
            lastMessage: msg.content,
            lastUpdated: msg.timestamp,
          );
        }
      }
    }
    return summaries.values.toList()
      ..sort((a, b) => b.lastUpdated.compareTo(a.lastUpdated));
  }

  @override
  Future<List<MessageModel>> fetchConversation(String conversationId) async {
    final currentUser = await _currentUser();
    final messages = _messagesBox.values
        .where((m) =>
            m.conversationId == conversationId &&
            _messageBelongsToUser(m, currentUser.id))
        .map((m) => MessageModel(
              id: m.id,
              senderId: m.senderId,
              content: m.content,
              timestamp: m.timestamp,
              isMine: m.senderId == currentUser.id,
              conversationId: m.conversationId,
              recipientId: m.recipientId,
            ))
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    return messages;
  }

  @override
  Future<MessageModel> sendMessage(
      String conversationId, String message) async {
    final currentUser = await _currentUser();
    final recipientId =
        _recipientForConversation(conversationId, currentUser.id);
    if (recipientId == null || recipientId == currentUser.id) {
      throw ApiException('Unable to find another user for this conversation.');
    }
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final msg = MessageModel(
      id: id,
      senderId: currentUser.id,
      content: message,
      timestamp: DateTime.now(),
      isMine: true,
      conversationId: conversationId,
      recipientId: recipientId,
    );
    await _messagesBox.put(id, msg);
    return msg;
  }

  @override
  Future<MessageModel> sendMessageWithSender(MessageModel msg) async {
    final storedMessage = MessageModel(
      id: msg.id,
      senderId: msg.senderId,
      content: msg.content,
      timestamp: msg.timestamp,
      isMine: msg.isMine,
      conversationId: msg.conversationId,
      recipientId: msg.recipientId ??
          (msg.conversationId == null
              ? null
              : _recipientForConversation(msg.conversationId!, msg.senderId)),
    );
    await _messagesBox.put(storedMessage.id, storedMessage);
    return storedMessage;
  }

  Future<User> _currentUser() async {
    final userJson = await tokenStorage.userJson;
    if (userJson == null) {
      throw ApiException('Please sign in first.');
    }
    return User.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
  }

  Future<void> _ensureOwnsListing(ListingModel listing) async {
    final currentUser = await _currentUser();
    if (listing.sellerId != currentUser.id) {
      throw ApiException('Only the seller can edit or remove this listing.');
    }
  }

  bool _messageBelongsToUser(MessageModel message, String userId) {
    if (message.senderId == userId || message.recipientId == userId) {
      return true;
    }
    final conversationId = message.conversationId;
    if (conversationId == null) return false;
    final listing = _listingsBox.get(conversationId);
    return listing?.sellerId == userId && message.senderId != userId;
  }

  String? _recipientForConversation(String conversationId, String senderId) {
    final listing = _listingsBox.get(conversationId);
    if (listing != null && listing.sellerId != senderId) {
      return listing.sellerId;
    }

    final conversationMessages = _messagesBox.values
        .where((message) => message.conversationId == conversationId)
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    for (final message in conversationMessages) {
      if (message.senderId != senderId) return message.senderId;
      if (message.recipientId != null && message.recipientId != senderId) {
        return message.recipientId;
      }
    }
    return listing?.sellerId;
  }

  ListingModel _withSellerName(ListingModel listing) {
    return ListingModel(
      id: listing.id,
      title: listing.title,
      description: listing.description,
      imageUrl: listing.imageUrl,
      price: listing.price,
      location: listing.location,
      sellerId: listing.sellerId,
      category: listing.category,
      status: listing.status,
      plantId: listing.plantId,
      sellerName: _usernameForUserId(listing.sellerId),
    );
  }

  String _usernameForUserId(String userId) {
    for (final stored in _accountsBox.values) {
      final account = Map<String, dynamic>.from(stored as Map);
      if (account['id']?.toString() == userId) {
        final username = account['username']?.toString().trim();
        if (username != null && username.isNotEmpty) return username;
      }
    }
    return 'User $userId';
  }
}
