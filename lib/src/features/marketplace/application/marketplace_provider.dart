import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/repository_providers.dart';
import '../../../core/repositories/repository_cache.dart';
import '../../auth/application/auth_provider.dart';
import '../domain/marketplace_models.dart';
import '../domain/marketplace_repository.dart';

final marketplaceListingsProvider =
    AsyncNotifierProvider<MarketplaceListingsNotifier, List<ListingModel>>(
  () => MarketplaceListingsNotifier(),
  name: 'MarketplaceListingsProvider',
);

final listingDetailProvider =
    AsyncNotifierProvider.family<ListingDetailNotifier, ListingModel?, String>(
  () => ListingDetailNotifier(),
  name: 'ListingDetailProvider',
);

final inboxProvider =
    AsyncNotifierProvider<InboxNotifier, List<ConversationSummaryModel>>(
  () => InboxNotifier(),
  name: 'InboxProvider',
);

final conversationProvider = AsyncNotifierProvider.family<ConversationNotifier,
    List<MessageModel>, String>(
  () => ConversationNotifier(),
  name: 'ConversationProvider',
);

class MarketplaceListingsNotifier extends AsyncNotifier<List<ListingModel>> {
  final RepositoryCache<List<ListingModel>> _cache = RepositoryCache();
  MarketplaceRepository get _repository =>
      ref.read(marketplaceRepositoryProvider);

  @override
  Future<List<ListingModel>> build() async {
    return _cache.getCached(() => _repository.fetchListings());
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(
      await _cache.getCached(
        () => _repository.fetchListings(forceRefresh: true),
        forceRefresh: true,
      ),
    );
  }

  Future<void> deleteListing(String listingId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteListing(listingId);
      _cache.invalidate();
      state = AsyncValue.data(
        await _cache.getCached(
          () => _repository.fetchListings(forceRefresh: true),
          forceRefresh: true,
        ),
      );
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }
}

class ListingDetailNotifier extends FamilyAsyncNotifier<ListingModel?, String> {
  MarketplaceRepository get _repository =>
      ref.read(marketplaceRepositoryProvider);

  @override
  Future<ListingModel?> build(String listingId) async {
    return await _repository.fetchListingDetail(listingId);
  }

  Future<void> refresh(String listingId) async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(await _repository.fetchListingDetail(listingId));
  }
}

class InboxNotifier extends AsyncNotifier<List<ConversationSummaryModel>> {
  MarketplaceRepository get _repository =>
      ref.read(marketplaceRepositoryProvider);

  @override
  Future<List<ConversationSummaryModel>> build() async {
    ref.watch(authProvider);
    return _repository.fetchInbox();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(await _repository.fetchInbox(forceRefresh: true));
  }
}

class ConversationNotifier
    extends FamilyAsyncNotifier<List<MessageModel>, String> {
  MarketplaceRepository get _repository =>
      ref.read(marketplaceRepositoryProvider);

  @override
  Future<List<MessageModel>> build(String conversationId) async {
    ref.watch(authProvider);
    return await _repository.fetchConversation(conversationId);
  }

  Future<void> sendMessage(String conversationId, String message) async {
    state = const AsyncValue.loading();
    try {
      await _repository.sendMessage(conversationId, message);
      state =
          AsyncValue.data(await _repository.fetchConversation(conversationId));
      ref.invalidate(inboxProvider);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> refresh(String conversationId) async {
    state = const AsyncValue.loading();
    state =
        AsyncValue.data(await _repository.fetchConversation(conversationId));
  }
}
