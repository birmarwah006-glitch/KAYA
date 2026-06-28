// lib/pages/style_onboarding.dart
// Shown on first launch OR accessible via Profile tab
// User pastes their Pinterest board URL → backend analyzes → Style DNA revealed

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/swipe_provider.dart';
import '../services/api_service.dart';

class StyleOnboardingPage extends StatefulWidget {
  final bool isModal; // true when opened from Profile, false on first launch
  const StyleOnboardingPage({super.key, this.isModal = false});

  @override
  State<StyleOnboardingPage> createState() => _StyleOnboardingPageState();
}

class _StyleOnboardingPageState extends State<StyleOnboardingPage> {
  final _ctrl = TextEditingController();
  bool _submitted = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final url = _ctrl.text.trim();
    if (url.isEmpty) return;

    setState(() => _submitted = true);

    final provider = context.read<SwipeProvider>();
    final dna = await provider.analyzeLink(url);

    if (!mounted) return;

    if (dna != null) {
      // Show DNA result sheet
      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _StyleDNASheet(dna: dna),
      );
      if (widget.isModal) Navigator.pop(context);
    } else {
      setState(() => _submitted = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not analyse that link. Try a public Pinterest board.',
            style: GoogleFonts.inter(fontSize: 13),
          ),
          backgroundColor: const Color(0xFF1A1A1A),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final analyzing = context.watch<SwipeProvider>().analyzingStyle;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 40, 28, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.isModal)
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close, color: Color(0xFF555555), size: 22),
                ),
              const Spacer(flex: 1),

              // ── Headline ────────────────────────────────────────────────
              Text(
                'Your Style,\nDecoded.',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 42,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFE8D5B7),
                  height: 1.1,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Paste a Pinterest board, Instagram saved collection,\nor any inspiration link. Our AI maps your aesthetic.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF666666),
                  height: 1.6,
                  letterSpacing: 0.2,
                ),
              ),

              const Spacer(flex: 2),

              // ── Input ────────────────────────────────────────────────────
              Text(
                'INSPIRATION LINK',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  color: const Color(0xFF555555),
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _ctrl,
                enabled: !analyzing,
                style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  hintText: 'https://pinterest.com/yourboard/',
                  hintStyle: GoogleFonts.inter(
                    color: const Color(0xFF3A3A3A),
                    fontSize: 14,
                  ),
                  filled: true,
                  fillColor: const Color(0xFF111111),
                  prefixIcon: const Icon(Icons.link_rounded, color: Color(0xFF444444), size: 18),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF222222), width: 0.5),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFF222222), width: 0.5),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Color(0xFFE8D5B7), width: 1),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),

              const SizedBox(height: 16),

              // ── Submit button ────────────────────────────────────────────
              GestureDetector(
                onTap: analyzing ? null : _submit,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: analyzing
                        ? const Color(0xFF1A1A1A)
                        : const Color(0xFFE8D5B7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: analyzing
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.5,
                                  color: Color(0xFF888888),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'Reading your aesthetic…',
                                style: GoogleFonts.inter(
                                  color: const Color(0xFF888888),
                                  fontSize: 13,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          )
                        : Text(
                            'Decode My Style',
                            style: GoogleFonts.inter(
                              color: Colors.black,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // ── Skip ─────────────────────────────────────────────────────
              if (!widget.isModal)
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.pushReplacementNamed(context, '/home'),
                    child: Text(
                      'Skip for now',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFF444444),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),

              const Spacer(flex: 1),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Style DNA Result Sheet ─────────────────────────────────────────────────────
class _StyleDNASheet extends StatelessWidget {
  final StyleDNA dna;
  const _StyleDNASheet({required this.dna});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0D0D0D),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // drag handle
          Center(
            child: Container(
              width: 36,
              height: 3,
              decoration: BoxDecoration(
                color: const Color(0xFF2A2A2A),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Aesthetic label
          Text(
            'YOUR AESTHETIC',
            style: GoogleFonts.inter(
              fontSize: 10,
              color: const Color(0xFF555555),
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            dna.aesthetic.isEmpty ? 'Curated' : dna.aesthetic,
            style: GoogleFonts.playfairDisplay(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFE8D5B7),
              height: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            dna.summary,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: const Color(0xFF888888),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 24),

          // Style tags
          if (dna.styleTags.isNotEmpty) ...[
            _SectionLabel('STYLE SIGNATURES'),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: dna.styleTags
                  .take(8)
                  .map((t) => _DNAChip(label: t))
                  .toList(),
            ),
            const SizedBox(height: 20),
          ],

          // Brands
          if (dna.brands.isNotEmpty) ...[
            _SectionLabel('BRANDS YOU\'LL LOVE'),
            const SizedBox(height: 10),
            Text(
              dna.brands.take(5).join('  ·  '),
              style: GoogleFonts.inter(
                fontSize: 13,
                color: const Color(0xFF999999),
                letterSpacing: 0.3,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
          ],

          // Color palette dots
          if (dna.colorPalette.isNotEmpty) ...[
            _SectionLabel('COLOR STORY'),
            const SizedBox(height: 10),
            Row(
              children: dna.colorPalette.take(5).map((c) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: const Color(0xFF2A2A2A), width: 0.5),
                      color: _parseColor(c),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
          ],

          // CTA
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                color: const Color(0xFFE8D5B7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  'Start Discovering',
                  style: GoogleFonts.inter(
                    color: Colors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _SectionLabel(String label) => Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 10,
          color: const Color(0xFF444444),
          letterSpacing: 2,
        ),
      );

  Color _parseColor(String name) {
    // Map common color names to hex, fallback to champagne
    const map = {
      'black': Color(0xFF1A1A1A),
      'white': Color(0xFFF5F5F5),
      'cream': Color(0xFFF5F0E8),
      'beige': Color(0xFFD4C5A9),
      'camel': Color(0xFFC19A6B),
      'tan': Color(0xFFD2B48C),
      'navy': Color(0xFF1B2A4A),
      'grey': Color(0xFF888888),
      'gray': Color(0xFF888888),
      'brown': Color(0xFF6B4226),
      'burgundy': Color(0xFF800020),
      'red': Color(0xFFCC2936),
      'blush': Color(0xFFFFB7C5),
      'pink': Color(0xFFFFAFC5),
      'gold': Color(0xFFD4AF37),
      'silver': Color(0xFFC0C0C0),
      'green': Color(0xFF2D6A4F),
      'olive': Color(0xFF6B6B23),
      'blue': Color(0xFF3A6EA5),
      'cobalt': Color(0xFF0047AB),
      'ivory': Color(0xFFFFFFF0),
      'champagne': Color(0xFFE8D5B7),
    };
    final lower = name.toLowerCase();
    for (final entry in map.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    return const Color(0xFFE8D5B7);
  }
}

class _DNAChip extends StatelessWidget {
  final String label;
  const _DNAChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF2A2A2A), width: 0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 11,
          color: const Color(0xFF999999),
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}