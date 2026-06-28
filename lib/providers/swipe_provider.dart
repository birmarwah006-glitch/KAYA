// lib/providers/swipe_provider.dart

import 'package:flutter/foundation.dart';
import '../models/item_model.dart';
import '../services/api_service.dart';

enum FeedStatus { idle, loading, ready, error }

class SwipeProvider extends ChangeNotifier {
  final String userId;

  SwipeProvider({this.userId = 'local_user'});

  // ── Feed state ────────────────────────────────────────────────────────────
  List<Item> _deck = [];
  FeedStatus _status = FeedStatus.idle;
  String? _error;
  bool _fetchingMore = false; // guards against double-fetch

  List<Item> get deck => _deck;
  FeedStatus get status => _status;
  String? get error => _error;
  bool get isLoading => _status == FeedStatus.loading;

  // ── Liked items ───────────────────────────────────────────────────────────
  final List<Item> _likedItems = [];
  List<Item> get likedItems => List.unmodifiable(_likedItems);
  bool isLiked(int id) => _likedItems.any((i) => i.id == id);

  // ── Style profile ─────────────────────────────────────────────────────────
  StyleDNA? _styleDNA;
  StyleDNA? get styleDNA => _styleDNA;
  bool _analyzingStyle = false;
  bool get analyzingStyle => _analyzingStyle;

  // ── Initial feed load ─────────────────────────────────────────────────────
  Future<void> loadFeed() async {
    _status = FeedStatus.loading;
    _error = null;
    notifyListeners();

    try {
      _deck = await ApiService.getFeed(userId, limit: 30);
      _status = FeedStatus.ready;
    } catch (e) {
      _deck = MockData.items;
      _status = FeedStatus.ready;
      _error = 'Offline mode — showing curated picks';
    }
    notifyListeners();
  }

  // ── Append more cards to keep the loop endless ────────────────────────────
  Future<void> fetchMore() async {
    if (_fetchingMore) return;
    _fetchingMore = true;
    try {
      final more = await ApiService.getFeed(userId, limit: 30);
      if (more.isNotEmpty) {
        _deck = [..._deck, ...more];
        notifyListeners();
      }
    } catch (_) {
      // if backend hiccups, recycle existing deck so it never dead-ends
      if (_deck.isNotEmpty) {
        _deck = [..._deck, ..._deck];
        notifyListeners();
      }
    } finally {
      _fetchingMore = false;
    }
  }

  // ── Swipes ────────────────────────────────────────────────────────────────
  void swipeLike(Item item) {
    if (!_likedItems.any((i) => i.id == item.id)) {
      _likedItems.add(item);
    }
    ApiService.sendSwipe(userId: userId, item: item, action: 'like');
    notifyListeners();
  }

  void swipePass(Item item) {
    ApiService.sendSwipe(userId: userId, item: item, action: 'pass');
  }

  void removeLiked(int id) {
    _likedItems.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  // ── Pinterest style analysis ──────────────────────────────────────────────
  Future<StyleDNA?> analyzeLink(String url) async {
    _analyzingStyle = true;
    notifyListeners();

    _styleDNA = await ApiService.analyzeStyleLink(userId, url);

    _analyzingStyle = false;
    notifyListeners();

    if (_styleDNA != null) await loadFeed();
    return _styleDNA;
  }

  Future<void> loadStyleProfile() async {
    _styleDNA = await ApiService.getStyleProfile(userId);
    if (_styleDNA != null) notifyListeners();
  }
}