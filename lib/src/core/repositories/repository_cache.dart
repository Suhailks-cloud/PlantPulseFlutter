import 'dart:async';

class RepositoryCache<T> {
  T? _cache;
  DateTime? _cachedAt;

  bool get hasCache => _cache != null;

  void invalidate() {
    _cache = null;
    _cachedAt = null;
  }

  Future<T> getCached(
    Future<T> Function() fetcher, {
    Duration ttl = const Duration(minutes: 5),
    bool forceRefresh = false,
  }) async {
    final now = DateTime.now();

    if (!forceRefresh && _cache != null && _cachedAt != null) {
      final age = now.difference(_cachedAt!);
      if (age <= ttl) {
        return _cache as T;
      }
    }

    final value = await fetcher();
    _cache = value;
    _cachedAt = now;
    return value;
  }
}
