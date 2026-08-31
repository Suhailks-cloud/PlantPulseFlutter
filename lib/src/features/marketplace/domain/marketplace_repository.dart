import 'marketplace_models.dart';

abstract class MarketplaceRepository {
  Future<List<ListingModel>> fetchListings({bool forceRefresh = false});
  Future<ListingModel> fetchListingDetail(String listingId);
  Future<ListingModel> createListing(Map<String, dynamic> payload);
  Future<ListingModel> updateListing(String listingId, Map<String, dynamic> payload);
  Future<void> deleteListing(String listingId);
  Future<List<ConversationSummaryModel>> fetchInbox({bool forceRefresh = false});
  Future<List<MessageModel>> fetchConversation(String conversationId);
  Future<MessageModel> sendMessage(String conversationId, String message);
  Future<MessageModel> sendMessageWithSender(MessageModel msg);
}
