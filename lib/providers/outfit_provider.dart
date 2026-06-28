import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:tinderforclothes_app/models/item_model.dart';
import 'package:tinderforclothes_app/providers/outfit_provider.dart';

class OutfitBuilderPage extends StatefulWidget {
  const OutfitBuilderPage({super.key});

  @override
  State<OutfitBuilderPage> createState() => _OutfitBuilderPageState();
}

class _OutfitBuilderPageState extends State<OutfitBuilderPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  static const _categories = [
    ('top',       'Tops',      Icons.checkroom_outlined),
    ('bottom',    'Bottoms',   Icons.expand_more_outlined),
    ('shoes',     'Shoes',     Icons.directions_walk_outlined),
    ('bag',       'Bags',      Icons.shopping_bag_outlined),
    ('jewellery', 'Jewellery', Icons.diamond_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OutfitProvider>();

    return SafeArea(
      child: Column(
        children: [
          _buildHeader(provider),
          _buildOutfitPreview(provider),
          _buildCategoryTabs(),
          Expanded(child: _buildItemGrid(provider)),
          if (provider.canPost) _buildPostBar(provider),
        ],
      ),
    );
  }

  Widget _buildHeader(OutfitProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('OUTFIT',
              style: GoogleFonts.playfairDisplay(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFE8D5B7),
                  letterSpacing: 4)),
          if (provider.filledCount > 0)
            GestureDetector(
              onTap: () => provider.clearAll(),
              child: Text('Clear',
                  style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF666666),
                      letterSpacing: 0.5)),
            ),
        ],
      ),
    );
  }

  Widget _buildOutfitPreview(OutfitProvider provider) {
    return Container(
      height: 110,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: _categories.map((cat) {
          final item = provider.getSlot(cat.$1);
          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (item != null) provider.clearSlot(cat.$1);
              },
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D0D0D),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: item != null
                        ? const Color(0xFFE8D5B7).withOpacity(0.4)
                        : const Color(0xFF1A1A1A),
                    width: 0.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: item != null
                      ? Stack(fit: StackFit.expand, children: [
                          CachedNetworkImage(
                              imageUrl: item.imageUrl, fit: BoxFit.cover),
                          Positioned(
                            top: 3, right: 3,
                            child: Container(
                              width: 16, height: 16,
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.7),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close,
                                  size: 10, color: Colors.white),
                            ),
                          ),
                        ])
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(cat.$3,
                                size: 18, color: const Color(0xFF333333)),
                            const SizedBox(height: 4),
                            Text(cat.$2,
                                style: GoogleFonts.inter(
                                    fontSize: 8,
                                    color: const Color(0xFF333333),
                                    letterSpacing: 0.5)),
                          ],
                        ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF1A1A1A), width: 0.5)),
      ),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        indicatorColor: const Color(0xFFE8D5B7),
        indicatorWeight: 1,
        labelColor: const Color(0xFFE8D5B7),
        unselectedLabelColor: const Color(0xFF444444),
        labelStyle:
            GoogleFonts.inter(fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.w500),
        unselectedLabelStyle:
            GoogleFonts.inter(fontSize: 11, letterSpacing: 1.5),
        tabs: _categories
            .map((c) => Tab(text: c.$2.toUpperCase()))
            .toList(),
      ),
    );
  }

  Widget _buildItemGrid(OutfitProvider provider) {
    return TabBarView(
      controller: _tabController,
      children: _categories.map((cat) {
        final items = MockData.items
            .where((i) => i.category == cat.$1)
            .toList();
        final selected = provider.getSlot(cat.$1);

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.75,
          ),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final item = items[i];
            final isSelected = selected?.id == item.id;
            return GestureDetector(
              onTap: () => provider.setSlot(cat.$1, item),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFFE8D5B7)
                        : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Stack(fit: StackFit.expand, children: [
                    CachedNetworkImage(
                      imageUrl: item.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                          color: const Color(0xFF111111)),
                      errorWidget: (_, __, ___) =>
                          Container(color: const Color(0xFF111111)),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            stops: const [0.5, 1.0],
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.85)
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 10, right: 10, bottom: 8,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(item.brand,
                              style: GoogleFonts.inter(
                                  fontSize: 9,
                                  color: const Color(0xFFE8D5B7),
                                  letterSpacing: 1.5,
                                  fontWeight: FontWeight.w500)),
                          Text(item.title,
                              style: GoogleFonts.playfairDisplay(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                          if (item.price != null)
                            Text('₹${item.price!.toStringAsFixed(0)}',
                                style: GoogleFonts.inter(
                                    fontSize: 10,
                                    color:
                                        Colors.white.withOpacity(0.6))),
                        ],
                      ),
                    ),
                    if (isSelected)
                      Positioned(
                        top: 8, right: 8,
                        child: Container(
                          width: 22, height: 22,
                          decoration: const BoxDecoration(
                            color: Color(0xFFE8D5B7),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check,
                              size: 13, color: Colors.black),
                        ),
                      ),
                  ]),
                ),
              ),
            );
          },
        );
      }).toList(),
    );
  }

  Widget _buildPostBar(OutfitProvider provider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: Color(0xFF0A0A0A),
        border:
            Border(top: BorderSide(color: Color(0xFF1A1A1A), width: 0.5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _showPostSheet(provider),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8D5B7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    'Post Outfit  ·  ₹${provider.totalPrice.toStringAsFixed(0)}',
                    style: GoogleFonts.inter(
                        color: Colors.black,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showPostSheet(OutfitProvider provider) {
    final captionCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF111111),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
            24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36, height: 3,
                decoration: BoxDecoration(
                    color: const Color(0xFF333333),
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            Text('Post Your Outfit',
                style: GoogleFonts.playfairDisplay(
                    color: const Color(0xFFE8D5B7),
                    fontSize: 18,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('${provider.filledCount} pieces  ·  ₹${provider.totalPrice.toStringAsFixed(0)} total',
                style: GoogleFonts.inter(
                    color: const Color(0xFF666666), fontSize: 12)),
            const SizedBox(height: 20),
            TextField(
              controller: captionCtrl,
              style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Add a caption... (optional)',
                hintStyle: GoogleFonts.inter(
                    color: const Color(0xFF555555), fontSize: 14),
                filled: true,
                fillColor: const Color(0xFF1A1A1A),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                        color: Color(0xFF2A2A2A), width: 0.5)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                        color: Color(0xFF2A2A2A), width: 0.5)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                        color: Color(0xFFE8D5B7), width: 1)),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('Outfit posted!',
                      style: GoogleFonts.inter(fontSize: 13)),
                  backgroundColor: const Color(0xFF1A1A1A),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ));
                provider.clearAll();
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                    color: const Color(0xFFE8D5B7),
                    borderRadius: BorderRadius.circular(12)),
                child: Center(
                  child: Text('Share to Feed',
                      style: GoogleFonts.inter(
                          color: Colors.black,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}