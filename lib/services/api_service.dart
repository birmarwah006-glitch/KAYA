// lib/services/api_service.dart
// Connects Flutter frontend to the Elite Edit FastAPI ML backend

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/item_model.dart';

class ApiService {
  // ── Change this to your Render URL once deployed ──────────────────────────
  static const String baseUrl = 'https://kaya-backedn.onrender.com';
  // e.g. 'https://elite-edit-backend.onrender.com'

  static const Duration _timeout = Duration(seconds: 12);

  // ── /feed ─────────────────────────────────────────────────────────────────
  // Returns ranked items for the user. Falls back to mock data if backend down.
  static Future<List<Item>> getFeed(String userId, {int limit = 20}) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/feed'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'user_id': userId, 'limit': limit}),
          )
          .timeout(_timeout);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final items = data['items'] as List<dynamic>;
        return items.map((j) => Item.fromJson(j)).toList();
      }
    } catch (_) {
      // backend not reachable — fall through to mock
    }
    // Fallback: mock data so the app works offline / during dev
    return MockData.items;
  }

  // ── /swipe ────────────────────────────────────────────────────────────────
  // Saves the swipe action AND updates the style vector on the backend.
  static Future<void> sendSwipe({
    required String userId,
    required Item item,
    required String action, // 'like' | 'pass'
  }) async {
    try {
      await http
          .post(
            Uri.parse('$baseUrl/swipe'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'user_id': userId,
              'item_id': item.id,
              'action': action,
              'item_title': item.title,
              'item_tags': item.tags,
            }),
          )
          .timeout(_timeout);
    } catch (_) {
      // fire-and-forget: if it fails, the local state is still correct
    }
  }

  // ── /style/analyze ────────────────────────────────────────────────────────
  // Sends a Pinterest board URL, gets back a Style DNA object.
  static Future<StyleDNA?> analyzeStyleLink(String userId, String url) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/style/analyze'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'user_id': userId, 'url': url}),
          )
          .timeout(const Duration(seconds: 30)); // LLM call takes a bit

      if (res.statusCode == 200) {
        return StyleDNA.fromJson(jsonDecode(res.body));
      }
    } catch (_) {}
    return null;
  }

  // ── /style/{user_id} ─────────────────────────────────────────────────────
  // Fetches the user's existing style profile (aesthetic, tags, etc.)
  static Future<StyleDNA?> getStyleProfile(String userId) async {
    try {
      final res = await http
          .get(Uri.parse('$baseUrl/style/$userId'))
          .timeout(_timeout);

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['exists'] == true) {
          return StyleDNA.fromProfileJson(data);
        }
      }
    } catch (_) {}
    return null;
  }
}

// ── StyleDNA model ────────────────────────────────────────────────────────────
class StyleDNA {
  final String aesthetic;
  final List<String> styleTags;
  final List<String> keyPieces;
  final List<String> colorPalette;
  final List<String> brands;
  final String summary;

  const StyleDNA({
    required this.aesthetic,
    required this.styleTags,
    required this.keyPieces,
    required this.colorPalette,
    required this.brands,
    required this.summary,
  });

  factory StyleDNA.fromJson(Map<String, dynamic> j) => StyleDNA(
        aesthetic: j['aesthetic'] ?? '',
        styleTags: _list(j['style_tags']),
        keyPieces: _list(j['key_pieces']),
        colorPalette: _list(j['color_palette']),
        brands: _list(j['brands']),
        summary: j['summary'] ?? '',
      );

  // Profile endpoint has a slightly different shape
  factory StyleDNA.fromProfileJson(Map<String, dynamic> j) => StyleDNA(
        aesthetic: j['aesthetic'] ?? '',
        styleTags: _list(j['style_tags']),
        keyPieces: _list((j['style_data'] as Map?)?['key_pieces']),
        colorPalette: _list((j['style_data'] as Map?)?['color_palette']),
        brands: _list((j['style_data'] as Map?)?['brands']),
        summary: (j['style_data'] as Map?)?['summary'] ?? '',
      );

  static List<String> _list(dynamic v) =>
      v == null ? [] : List<String>.from(v as List);
}

// ── Outfit model ───────────────────────────────────────────────────────────────
class Outfit {
  final int id;
  final String userId;
  final String title;
  final List<String> itemImages;
  final String coverImage;
  int likeCount;
  bool likedByMe;

  Outfit({
    required this.id,
    required this.userId,
    required this.title,
    required this.itemImages,
    required this.coverImage,
    required this.likeCount,
    required this.likedByMe,
  });

  factory Outfit.fromJson(Map<String, dynamic> j) => Outfit(
        id: (j['id'] as num).toInt(),
        userId: j['user_id'] ?? '',
        title: j['title'] ?? '',
        itemImages: j['item_images'] == null
            ? []
            : List<String>.from(j['item_images'] as List),
        coverImage: j['cover_image'] ?? '',
        likeCount: j['like_count'] ?? 0,
        likedByMe: j['liked_by_me'] ?? false,
      );
}

// ── Outfit API calls (extension on ApiService) ─────────────────────────────────
extension OutfitApi on ApiService {
  static Future<Outfit?> createOutfit({
    required String userId,
    required String title,
    required List<int> itemIds,
    required List<String> itemImages,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse('${ApiService.baseUrl}/outfit/create'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'user_id': userId,
              'title': title,
              'item_ids': itemIds,
              'item_images': itemImages,
            }),
          )
          .timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data['outfit'] != null) return Outfit.fromJson(data['outfit']);
      }
    } catch (_) {}
    return null;
  }

  static Future<List<Outfit>> getOutfitFeed(String userId) async {
    try {
      final res = await http
          .get(Uri.parse('${ApiService.baseUrl}/outfit/feed?user_id=$userId&limit=50'))
          .timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return (data['outfits'] as List).map((j) => Outfit.fromJson(j)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<Map<String, dynamic>?> toggleLike({
    required String userId,
    required int outfitId,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse('${ApiService.baseUrl}/outfit/like'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'user_id': userId, 'outfit_id': outfitId}),
          )
          .timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) return jsonDecode(res.body);
    } catch (_) {}
    return null;
  }

  static Future<List<Outfit>> getMyOutfits(String userId) async {
    try {
      final res = await http
          .get(Uri.parse('${ApiService.baseUrl}/outfit/mine/$userId'))
          .timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return (data['outfits'] as List).map((j) => Outfit.fromJson(j)).toList();
      }
    } catch (_) {}
    return [];
  }
}