// lib/pages/swipepage.dart
// SwipePage now loads from backend via SwipeProvider
// Every swipe fires POST /swipe to update the style vector

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/item_model.dart';
import '../providers/swipe_provider.dart';
import 'inventory.dart';
import 'style_onboarding.dart';
import 'outfit_builder.dart';
import 'discover_feed.dart';

// ─────────────────────────────────────────────
// Shell with BottomNavigationBar
// ─────────────────────────────────────────────
class EliteEditShell extends StatefulWidget {
  const EliteEditShell({super.key});

  @override
  State<EliteEditShell> createState() => _EliteEditShellState();
}

class _EliteEditShellState extends State<EliteEditShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Load feed + existing style profile on startup
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<SwipeProvider>();
      p.loadStyleProfile();
      p.loadFeed();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const SwipePage(),
      const LikedItemsPage(),
      const OutfitBuilderPage(),
      const DiscoverFeedPage(),
      _ProfilePage(onEditStyle: _openStyleOnboarding),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FB),
      body: Stack(
        children: [
          const Positioned.fill(child: _AuroraBackground()),
          IndexedStack(index: _currentIndex, children: pages),
        ],
      ),
      bottomNavigationBar: _EliteBottomNav(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }

  void _openStyleOnboarding() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.92,
        child: const StyleOnboardingPage(isModal: true),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Cloud Photo Background — real texture for glass to refract
// Uses a free Unsplash image (no attribution needed)
// ─────────────────────────────────────────────
class _AuroraBackground extends StatelessWidget {
  const _AuroraBackground();

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: 'https://images.unsplash.com/photo-1509114397022-ed747cca3f65?w=1080&q=80&fit=crop',
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      placeholder: (_, __) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE8A98C),
              Color(0xFFCE8A7E),
              Color(0xFF8C7E86),
              Color(0xFF5E6E78),
            ],
          ),
        ),
      ),
      errorWidget: (_, __, ___) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE8A98C),
              Color(0xFFCE8A7E),
              Color(0xFF8C7E86),
              Color(0xFF5E6E78),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Defined Glass Pane — crisp border, frost, rounded
// (matches the glassmorphism reference)
// ─────────────────────────────────────────────
class _GlassPane extends StatelessWidget {
  final Widget child;
  final double radius;
  final double blur;
  final double fillOpacity;
  final EdgeInsetsGeometry? padding;

  const _GlassPane({
    required this.child,
    this.radius = 28,
    this.blur = 24,
    this.fillOpacity = 0.14,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(fillOpacity + 0.06),
                Colors.white.withOpacity(fillOpacity),
              ],
            ),
            border: Border.all(color: Colors.white.withOpacity(0.5), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 30, offset: const Offset(0, 12), spreadRadius: -8,
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

class _EliteBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _EliteBottomNav({required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.14),
            border: Border(
              top: BorderSide(color: Colors.white.withOpacity(0.4), width: 0.6),
            ),
          ),
          child: SafeArea(
            child: SizedBox(
              height: 62,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItem(icon: Icons.auto_awesome_outlined,     label: 'Edit',     index: 0, currentIndex: currentIndex, onTap: onTap),
                  _NavItem(icon: Icons.favorite_border_rounded,   label: 'Loved',    index: 1, currentIndex: currentIndex, onTap: onTap),
                  _NavItem(icon: Icons.add_box_outlined,          label: 'Create',   index: 2, currentIndex: currentIndex, onTap: onTap),
                  _NavItem(icon: Icons.grid_view_outlined,        label: 'Discover', index: 3, currentIndex: currentIndex, onTap: onTap),
                  _NavItem(icon: Icons.person_outline_rounded,    label: 'Profile',  index: 4, currentIndex: currentIndex, onTap: onTap),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Aurora shader-gradient applied DIRECTLY to icon + label
const _auroraColors = [
  Color(0xFF6A3DFF), // violet
  Color(0xFF12C2FF), // cyan
  Color(0xFFFF4FD8), // pink
  Color(0xFF2AF598), // mint
  Color(0xFF6A3DFF), // loop
];

class _NavItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final int index, currentIndex;
  final ValueChanged<int> onTap;

  const _NavItem({
    required this.icon, required this.label, required this.index,
    required this.currentIndex, required this.onTap,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 4))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isActive = widget.index == widget.currentIndex;
    const inactive = Color(0xCCFFFFFF);

    return GestureDetector(
      onTap: () => widget.onTap(widget.index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 66,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            isActive
                ? AnimatedBuilder(
                    animation: _c,
                    builder: (_, child) => ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: (rect) {
                        final t = _c.value;
                        return LinearGradient(
                          begin: Alignment(-1 + t * 2, -1),
                          end: Alignment(1 - t * 2, 1),
                          colors: _auroraColors,
                          stops: [0.0, 0.25 + t * 0.15, 0.5 + t * 0.15, 0.75 + t * 0.1, 1.0],
                        ).createShader(rect);
                      },
                      child: child,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(widget.icon, color: Colors.white, size: 23),
                        const SizedBox(height: 3),
                        Text(
                          widget.label,
                          style: GoogleFonts.inter(
                            fontSize: 10, color: Colors.white,
                            letterSpacing: 0.8, fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(widget.icon, color: inactive, size: 22),
                      const SizedBox(height: 3),
                      Text(
                        widget.label,
                        style: GoogleFonts.inter(
                          fontSize: 10, color: inactive,
                          letterSpacing: 0.8, fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Swipe Page — reads deck from SwipeProvider
// ─────────────────────────────────────────────
class SwipePage extends StatefulWidget {
  const SwipePage({super.key});

  @override
  State<SwipePage> createState() => _SwipePageState();
}

class _SwipePageState extends State<SwipePage> {
  late final CardSwiperController _controller;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = CardSwiperController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _onSwipe(int prev, int? next, CardSwiperDirection dir) {
    final provider = context.read<SwipeProvider>();
    final deck = provider.deck;
    if (prev >= deck.length) return true;

    if (dir == CardSwiperDirection.right) {
      provider.swipeLike(deck[prev]);
      _showHeart();
    } else if (dir == CardSwiperDirection.left) {
      provider.swipePass(deck[prev]);
      // no stamp on pass — keep it clean
    }

    setState(() {
      _currentIndex = next ?? _currentIndex;
    });

    // ── ENDLESS LOOP ──
    // When we're within 5 cards of the end, fetch the next batch and append.
    if (deck.length - prev <= 5) {
      provider.fetchMore();
    }
    return true;
  }

  void _showHeart() {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _HeartPop(onDone: () => entry.remove()),
    );
    overlay.insert(entry);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SwipeProvider>();
    final deck = provider.deck;

    if (provider.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          strokeWidth: 1.5,
          color: Colors.white,
        ),
      );
    }

    return SafeArea(
      child: Column(
        children: [
          _buildHeader(provider),
          Expanded(
            child: deck.isEmpty
                ? _buildEmpty()
                : CardSwiper(
                    controller: _controller,
                    cardsCount: deck.length,
                    onSwipe: _onSwipe,
                    numberOfCardsDisplayed: 1,
                    backCardOffset: const Offset(0, 0),
                    scale: 1.0,
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    cardBuilder: (ctx, index, hPerc, vPerc) {
                      return _SwipeCard(item: deck[index]);
                    },
                  ),
          ),
          _buildActionRow(),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildHeader(SwipeProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'KAYA',
            style: GoogleFonts.alumniSans(
              fontSize: 34,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              letterSpacing: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _TinderButton(
            icon: Icons.close_rounded,
            iconColor: const Color(0xFFFF1744),
            onTap: () => _controller.swipe(CardSwiperDirection.left),
          ),
          const SizedBox(width: 40),
          _TinderButton(
            icon: Icons.favorite_rounded,
            iconColor: const Color(0xFF00E84A),
            onTap: () => _controller.swipe(CardSwiperDirection.right),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome_outlined, color: Colors.white.withOpacity(0.5), size: 48),
          const SizedBox(height: 16),
          Text('All caught up.',
              style: GoogleFonts.alumniSans(color: Colors.white.withOpacity(0.8), fontSize: 24)),
          const SizedBox(height: 6),
          Text('New drops arrive tomorrow.',
              style: GoogleFonts.inter(color: Colors.white.withOpacity(0.5), fontSize: 13, letterSpacing: 0.3)),
          const SizedBox(height: 24),
          GestureDetector(
            onTap: () => context.read<SwipeProvider>().loadFeed(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('Refresh',
                style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withOpacity(0.8)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Swipe Card
// ─────────────────────────────────────────────
class _SwipeCard extends StatelessWidget {
  final Item item;
  const _SwipeCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return _GlassPane(
      radius: 28,
      blur: 24,
      fillOpacity: 0.16,
      child: Column(
        children: [
          // Image — sits on a soft frosted white so garment stays clear
          Expanded(
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(10, 10, 10, 0),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: item.imageUrl.startsWith('http')
                    ? CachedNetworkImage(
                        imageUrl: item.imageUrl,
                        fit: BoxFit.contain,
                        fadeInDuration: const Duration(milliseconds: 120),
                        placeholder: (_, __) => Container(color: Colors.transparent),
                        errorWidget: (_, __, ___) => _placeholder(),
                      )
                    : _placeholder(),
              ),
            ),
          ),

          // Info footer — on the glass, white text
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    if (item.brand.isNotEmpty && item.brand.toLowerCase() != 'polyvore')
                      Expanded(
                        child: Text(
                          item.brand.toUpperCase(),
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 10, color: Colors.white.withOpacity(0.8),
                            letterSpacing: 1.5, fontWeight: FontWeight.w500,
                          ),
                        ),
                      )
                    else
                      const Spacer(),
                    if (item.score != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.22),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${(item.score! * 100).round()}% match',
                          style: GoogleFonts.inter(
                            fontSize: 9, color: Colors.white,
                            letterSpacing: 0.5, fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.alumniSans(
                    fontSize: 28, fontWeight: FontWeight.w600,
                    color: Colors.white, height: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6, runSpacing: 6,
                  children: item.tags.map((t) => _Tag(label: t)).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    final colors = [
      const Color(0xFF1A1218), const Color(0xFF121A18),
      const Color(0xFF18121A), const Color(0xFF1A1A12), const Color(0xFF121218),
    ];
    return Container(
      color: colors[item.id % colors.length],
      child: Center(
        child: Text(
          item.title.isNotEmpty ? item.title[0] : '?',
          style: GoogleFonts.alumniSans(
            fontSize: 80, color: Colors.white.withOpacity(0.08), fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 0.5),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 10, color: Colors.white.withOpacity(0.92),
          letterSpacing: 0.5, fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _TinderButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _TinderButton({
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            width: 66, height: 66,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  iconColor.withOpacity(0.30),
                  iconColor.withOpacity(0.10),
                ],
              ),
              border: Border.all(color: iconColor.withOpacity(0.6), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: iconColor.withOpacity(0.5),
                  blurRadius: 26, spreadRadius: -2,
                ),
              ],
            ),
            child: Icon(icon, color: iconColor, size: 32),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Heart Pop — small classy Instagram-style like
// ─────────────────────────────────────────────
class _HeartPop extends StatefulWidget {
  final VoidCallback onDone;
  const _HeartPop({required this.onDone});

  @override
  State<_HeartPop> createState() => _HeartPopState();
}

class _HeartPopState extends State<_HeartPop> with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _scale;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward().then((_) => widget.onDone());

    // pops in with a slight overshoot, then fades
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.4, end: 1.15).chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 45,
      ),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 40),
    ]).animate(_anim);

    _opacity = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 35),
    ]).animate(_anim);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, __) => Opacity(
          opacity: _opacity.value,
          child: Transform.scale(
            scale: _scale.value,
            child: Icon(
              Icons.favorite_rounded,
              color: Colors.white.withOpacity(0.95),
              size: 96,
              shadows: [
                Shadow(
                  color: Colors.black.withOpacity(0.35),
                  blurRadius: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Liked Items Page
// ─────────────────────────────────────────────
class LikedItemsPage extends StatelessWidget {
  const LikedItemsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final liked = context.watch<SwipeProvider>().likedItems;

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
            child: Row(
              children: [
                Text(
                  'LOVED',
                  style: GoogleFonts.alumniSans(
                    fontSize: 30, fontWeight: FontWeight.w600,
                    color: Colors.white, letterSpacing: 6,
                  ),
                ),
                if (liked.isNotEmpty) ...[
                  const Spacer(),
                  Text(
                    '${liked.length} pieces',
                    style: GoogleFonts.inter(fontSize: 12, color: Colors.white.withOpacity(0.7)),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: liked.isEmpty
                ? Center(
                    child: Text(
                      'Nothing yet.\nSwipe right to save.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.alumniSans(
                        color: Colors.white.withOpacity(0.6), fontSize: 22, height: 1.8,
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, crossAxisSpacing: 12,
                      mainAxisSpacing: 12, childAspectRatio: 0.72,
                    ),
                    itemCount: liked.length,
                    itemBuilder: (_, i) => _LikedCell(item: liked[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _LikedCell extends StatelessWidget {
  final Item item;
  const _LikedCell({required this.item});

  @override
  Widget build(BuildContext context) {
    return _GlassPane(
      radius: 18,
      blur: 20,
      fillOpacity: 0.14,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: item.imageUrl.startsWith('http')
                  ? CachedNetworkImage(imageUrl: item.imageUrl, fit: BoxFit.contain)
                  : Container(color: Colors.transparent),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
            child: Text(
              item.title,
              style: GoogleFonts.alumniSans(
                fontSize: 16, color: Colors.white,
                fontWeight: FontWeight.w600, height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Profile Page
// ─────────────────────────────────────────────
class _ProfilePage extends StatelessWidget {
  final VoidCallback onEditStyle;
  const _ProfilePage({required this.onEditStyle});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SwipeProvider>();
    final dna = provider.styleDNA;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PROFILE',
              style: GoogleFonts.alumniSans(
                fontSize: 30, fontWeight: FontWeight.w600,
                color: Colors.white, letterSpacing: 6,
              ),
            ),
            const SizedBox(height: 28),

            _GlassPane(
              radius: 20,
              blur: 20,
              fillOpacity: 0.14,
              padding: const EdgeInsets.all(20),
              child: dna != null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('YOUR AESTHETIC',
                          style: GoogleFonts.inter(fontSize: 10, color: Colors.white.withOpacity(0.6), letterSpacing: 2),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          dna.aesthetic.isEmpty ? 'Curated' : dna.aesthetic,
                          style: GoogleFonts.alumniSans(
                            fontSize: 32, fontWeight: FontWeight.w600, color: Colors.white,
                          ),
                        ),
                        if (dna.summary.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(dna.summary,
                            style: GoogleFonts.inter(fontSize: 13, color: Colors.white.withOpacity(0.7), height: 1.5),
                          ),
                        ],
                        if (dna.styleTags.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 6, runSpacing: 6,
                            children: dna.styleTags.take(6).map((t) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                border: Border.all(color: Colors.white.withOpacity(0.3)),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(t, style: GoogleFonts.inter(fontSize: 11, color: Colors.white.withOpacity(0.85))),
                            )).toList(),
                          ),
                        ],
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: onEditStyle,
                          child: Text('Update style →',
                            style: GoogleFonts.inter(
                              fontSize: 12, color: Colors.white.withOpacity(0.5), letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Style DNA not set',
                          style: GoogleFonts.alumniSans(fontSize: 22, color: Colors.white.withOpacity(0.6)),
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: onEditStyle,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.22),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white.withOpacity(0.4)),
                            ),
                            child: Center(
                              child: Text('Add Pinterest Board',
                                style: GoogleFonts.inter(
                                  color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                _StatCard(label: 'LIKED', value: '${provider.likedItems.length}'),
                const SizedBox(width: 12),
                _StatCard(label: 'SWIPED', value: provider.deck.isNotEmpty ? '${provider.deck.length}' : '—'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: _GlassPane(
        radius: 16,
        blur: 18,
        fillOpacity: 0.14,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.inter(fontSize: 10, color: Colors.white.withOpacity(0.5), letterSpacing: 2)),
            const SizedBox(height: 6),
            Text(value, style: GoogleFonts.alumniSans(fontSize: 34, color: Colors.white, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}