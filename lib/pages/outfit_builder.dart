// lib/pages/outfit_builder.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/item_model.dart';
import '../providers/swipe_provider.dart';
import '../services/api_service.dart';

class OutfitBuilderPage extends StatefulWidget {
  const OutfitBuilderPage({super.key});

  @override
  State<OutfitBuilderPage> createState() => _OutfitBuilderPageState();
}

class _OutfitBuilderPageState extends State<OutfitBuilderPage> {
  final List<Item> _selected = [];
  final _titleCtrl = TextEditingController();
  bool _posting = false;

  @override
  void dispose() { _titleCtrl.dispose(); super.dispose(); }

  void _toggle(Item item) {
    setState(() {
      if (_selected.any((i) => i.id == item.id)) {
        _selected.removeWhere((i) => i.id == item.id);
      } else {
        if (_selected.length >= 4) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Max 4 pieces per look', style: GoogleFonts.inter(fontSize: 13)),
              backgroundColor: Colors.black54, behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 1)),
          );
          return;
        }
        _selected.add(item);
      }
    });
  }

  Future<void> _post() async {
    if (_selected.isEmpty) return;
    final title = _titleCtrl.text.trim().isEmpty ? 'Untitled Look' : _titleCtrl.text.trim();
    setState(() => _posting = true);
    try {
      final result = await OutfitApi.createOutfit(
        userId: 'local_user', title: title,
        itemIds: _selected.map((i) => i.id).toList(),
        itemImages: _selected.map((i) => i.imageUrl).toList(),
      );
      setState(() => _posting = false);
      if (result != null) {
        _selected.clear(); _titleCtrl.clear(); setState(() {});
        showModalBottomSheet(context: context, backgroundColor: Colors.transparent, builder: (_) => _PostedSheet());
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not post. Is the backend running?', style: GoogleFonts.inter(fontSize: 13)),
            backgroundColor: Colors.black54, behavior: SnackBarBehavior.floating),
        );
      }
    } catch (_) { setState(() => _posting = false); }
  }

  @override
  Widget build(BuildContext context) {
    final liked = context.watch<SwipeProvider>().likedItems;
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
            child: Text('BUILD A LOOK',
              style: GoogleFonts.alumniSans(fontSize: 30, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: 6)),
          ),
          _buildPreview(),
          if (_selected.isNotEmpty) _buildPostBar(),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Text('TAP TO ADD  ·  ${_selected.length}/4',
              style: GoogleFonts.inter(fontSize: 10, color: Colors.white.withOpacity(0.6), letterSpacing: 2)),
          ),
          Expanded(
            child: liked.isEmpty
                ? Center(child: Text('Swipe right on some pieces first,\nthen build your look here.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.alumniSans(color: Colors.white.withOpacity(0.5), fontSize: 20, height: 1.7)))
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3, crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 0.7),
                    itemCount: liked.length,
                    itemBuilder: (_, i) {
                      final item = liked[i];
                      final isSelected = _selected.any((s) => s.id == item.id);
                      return _PickCell(item: item, selected: isSelected,
                        index: isSelected ? _selected.indexWhere((s) => s.id == item.id) + 1 : null,
                        onTap: () => _toggle(item));
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 200,
          margin: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.14),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.4), width: 1),
          ),
          child: _selected.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.add_photo_alternate_outlined, color: Colors.white.withOpacity(0.4), size: 32),
                  const SizedBox(height: 8),
                  Text('Your look appears here', style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withOpacity(0.5))),
                ]))
              : ClipRRect(borderRadius: BorderRadius.circular(20),
                  child: _CollageGrid(images: _selected.map((e) => e.imageUrl).toList())),
        ),
      ),
    );
  }

  Widget _buildPostBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Row(children: [
        Expanded(
          child: TextField(
            controller: _titleCtrl,
            style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Name your look…',
              hintStyle: GoogleFonts.inter(color: Colors.white.withOpacity(0.3), fontSize: 14),
              filled: true, fillColor: Colors.white.withOpacity(0.10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
        const SizedBox(width: 10),
        GestureDetector(
          onTap: _posting ? null : _post,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.22),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.4)),
                ),
                child: _posting
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 1.5, color: Colors.white))
                    : Text('Post', style: GoogleFonts.inter(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.5)),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _CollageGrid extends StatelessWidget {
  final List<String> images;
  const _CollageGrid({required this.images});

  @override
  Widget build(BuildContext context) {
    if (images.length == 1) return _img(images[0]);
    if (images.length == 2) return Row(children: [Expanded(child: _img(images[0])), const SizedBox(width: 2), Expanded(child: _img(images[1]))]);
    if (images.length == 3) return Row(children: [Expanded(child: _img(images[0])), const SizedBox(width: 2),
      Expanded(child: Column(children: [Expanded(child: _img(images[1])), const SizedBox(height: 2), Expanded(child: _img(images[2]))]))]);
    return Column(children: [
      Expanded(child: Row(children: [Expanded(child: _img(images[0])), const SizedBox(width: 2), Expanded(child: _img(images[1]))])),
      const SizedBox(height: 2),
      Expanded(child: Row(children: [Expanded(child: _img(images[2])), const SizedBox(width: 2), Expanded(child: _img(images[3]))])),
    ]);
  }

  Widget _img(String url) => url.startsWith('http')
      ? CachedNetworkImage(imageUrl: url, fit: BoxFit.contain, errorWidget: (_, __, ___) => Container(color: Colors.transparent))
      : Container(color: Colors.transparent);
}

class _PickCell extends StatelessWidget {
  final Item item;
  final bool selected;
  final int? index;
  final VoidCallback onTap;
  const _PickCell({required this.item, required this.selected, required this.index, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(selected ? 0.7 : 0.25), width: selected ? 1.5 : 0.8),
            ),
            child: Stack(fit: StackFit.expand, children: [
              Padding(padding: const EdgeInsets.all(4),
                child: item.imageUrl.startsWith('http')
                    ? CachedNetworkImage(imageUrl: item.imageUrl, fit: BoxFit.contain)
                    : Container(color: Colors.transparent)),
              if (selected) Container(
                color: Colors.black.withOpacity(0.35),
                child: Center(child: Container(width: 28, height: 28,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.85), shape: BoxShape.circle),
                  child: Center(child: Text('$index', style: GoogleFonts.inter(color: Colors.black, fontSize: 13, fontWeight: FontWeight.w700))))),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _PostedSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.14),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: Colors.white.withOpacity(0.3)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.check_circle_outline, color: Colors.white.withOpacity(0.9), size: 44),
            const SizedBox(height: 16),
            Text('Posted to the feed', style: GoogleFonts.alumniSans(fontSize: 28, color: Colors.white, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('Check the Discover tab to see it live.',
                style: GoogleFonts.inter(fontSize: 13, color: Colors.white.withOpacity(0.6))),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.22), borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.4))),
                child: Center(child: Text('Done', style: GoogleFonts.inter(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)))),
            ),
          ]),
        ),
      ),
    );
  }
}