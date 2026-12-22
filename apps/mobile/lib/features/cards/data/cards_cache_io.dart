import 'cards_cache.dart';

/// Only the browser build has an IndexedDB store (`cards_cache_web.dart`).
CardsCache browserCardsCache() => const NoCardsCache();
