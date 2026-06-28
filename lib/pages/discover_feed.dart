// lib/pages/discover_feed.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../providers/swipe_provider.dart';
import '../services/api_service.dart';

class DiscoverFeedPage extends StatefulWidget {
  const DiscoverFeedPage({super.key});

  @override
  State<DiscoverFeedPage> createState() => _DiscoverFeedPageState();
}

class _DiscoverFeedPageState extends State<DiscoverFeedPage> {
  List<Outfit> _outfits = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    final userId = context.read<SwipeProvider>().userId;
    final feed = await OutfitApi.getOutfitFeed(userId);
    if (!mounted) return;
    setState(() { _outfits = feed; _loading = false; });
  }

  Future<void> _toggleLike(Outfit o) async {
    final userId = context.read<SwipeProvider>().userId;
    setState(() { o.likedByMe = !o.likedByMe; o.likeCount += o.likedByMe ? 1 : -1; });
    final res = await OutfitApi.toggleLike(userId: userId, outfitId: o.id);
    if (res != null && mounted) setState(() => o.likeCount = res['like_count'] ?? o.likeCount);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
            child: Row(children: [
              Text('DISCOVER', style: GoogleFonts.alumniSans(fontSize: 30, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 6)),
              const Spacer(),
              GestureDetector(onTap: _load, child: Icon(Icons.refresh_rounded, color: Colors.white.withOpacity(0.6), size: 20)),
            ]),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(strokeWidth: 1.5, color: Colors.white))
                : _outfits.isEmpty ? _buildEmpty()
                : RefreshIndicator(onRefresh: _load, color: Colors.white, backgroundColor: Colors.transparent, child: _buildMasonry()),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.grid_view_rounded, color: Colors.white.withOpacity(0.4), size: 44),
      const SizedBox(height: 16),
      Text('No looks yet.', style: GoogleFonts.alumniSans(color: Colors.white.withOpacity(0.6), fontSize: 22)),
      const SizedBox(height: 6),
      Text('Build one in the Create tab to get started.', style: GoogleFonts.inter(color: Colors.white.withOpacity(0.5), fontSize: 13)),
    ]));
  }

  Widget _buildMasonry() {
    final left = <Outfit>[]; final right = <Outfit>[];
    for (var i = 0; i < _outfits.length; i++) (i.isEven ? left : right).add(_outfits[i]);
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Column(children: left.map((o) => _OutfitCard(outfit: o, onLike: () => _toggleLike(o))).toList())),
        const SizedBox(width: 12),
        Expanded(child: Column(children: right.map((o) => _OutfitCard(outfit: o, onLike: () => _toggleLike(o))).toList())),
      ]),
    );
  }
}

class _OutfitCard extends StatelessWidget {
  final Outfit outfit;
  final VoidCallback onLike;
  const _OutfitCard({required this.outfit, required this.onLike});

  @override
  Widget build(BuildContext context) {
    final images = outfit.itemImages.isEmpty ? [outfit.coverImage] : outfit.itemImages;
    return GestureDetector(
      onTap: () => _showDetail(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.14),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withOpacity(0.4), width: 1),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                  child: AspectRatio(aspectRatio: 0.8, child: _MiniCollage(images: images)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(outfit.title,
                      style: GoogleFonts.alumniSans(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w600, height: 1.2),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),
                    Row(children: [
                      GestureDetector(onTap: onLike,
                        child: Icon(outfit.likedByMe ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: outfit.likedByMe ? const Color(0xFFFF4F6D) : Colors.white.withOpacity(0.6), size: 18)),
                      const SizedBox(width: 6),
                      Text('${outfit.likeCount}', style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withOpacity(0.7))),
                      const Spacer(),
                      Text('${outfit.itemImages.length} pcs',
                          style: GoogleFonts.inter(fontSize: 10, color: Colors.white.withOpacity(0.5), letterSpacing: 0.5)),
                    ]),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: MediaQuery.of(context).size.height * 0.8,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.14),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: Column(children: [
              const SizedBox(height: 12),
              Container(width: 36, height: 3, decoration: BoxDecoration(color: Colors.white.withOpacity(0.3), borderRadius: BorderRadius.circular(2))),
              Padding(padding: const EdgeInsets.all(20),
                child: Text(outfit.title, style: GoogleFonts.alumniSans(fontSize: 28, color: Colors.white, fontWeight: FontWeight.w600))),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 0.75),
                  itemCount: outfit.itemImages.length,
                  itemBuilder: (_, i) => ClipRRect(borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(imageUrl: outfit.itemImages[i], fit: BoxFit.contain,
                      errorWidget: (_, __, ___) => Container(color: Colors.transparent))),
                ),
              ),
              const SizedBox(height: 24),
            ]),
          ),
        ),
      ),
    );
  }
}

class _MiniCollage extends StatelessWidget {
  final List<String> images;
  const _MiniCollage({required this.images});

  @override
  Widget build(BuildContext context) {
    final imgs = images.where((u) => u.startsWith('http')).toList();
    if (imgs.isEmpty) return Container(color: Colors.transparent);
    if (imgs.length == 1) return _img(imgs[0]);
    if (imgs.length == 2) return Column(children: [Expanded(child: _img(imgs[0])), const SizedBox(height: 2), Expanded(child: _img(imgs[1]))]);
    if (imgs.length == 3) return Column(children: [Expanded(flex: 2, child: _img(imgs[0])), const SizedBox(height: 2),
      Expanded(child: Row(children: [Expanded(child: _img(imgs[1])), const SizedBox(width: 2), Expanded(child: _img(imgs[2]))]))]);
    return Column(children: [
      Expanded(child: Row(children: [Expanded(child: _img(imgs[0])), const SizedBox(width: 2), Expanded(child: _img(imgs[1]))])),
      const SizedBox(height: 2),
      Expanded(child: Row(children: [Expanded(child: _img(imgs[2])), const SizedBox(width: 2), Expanded(child: _img(imgs[3]))])),
    ]);
  }

  Widget _img(String url) => CachedNetworkImage(imageUrl: url, fit: BoxFit.contain,
      errorWidget: (_, __, ___) => Container(color: Colors.transparent));
}