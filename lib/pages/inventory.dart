
// inventory_upload_page.dart
// Place this file at: lib/pages/inventory_upload_page.dart
//
// Additional dependency in pubspec.yaml:
//   image_picker: ^1.0.7
//
// iOS: add to Info.plist —
//   NSPhotoLibraryUsageDescription
//   NSCameraUsageDescription
// Android: add to AndroidManifest.xml —
//   <uses-permission android:name="android.permission.READ_MEDIA_IMAGES"/>

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tinderforclothes_app/models/item_model.dart';

class InventoryUploadPage extends StatefulWidget {
  const InventoryUploadPage({super.key});

  @override
  State<InventoryUploadPage> createState() => _InventoryUploadPageState();
}

class _InventoryUploadPageState extends State<InventoryUploadPage> {
  static const int _gridSize = 9;
  final List<_UploadSlot> _slots = List.generate(_gridSize, (i) => _UploadSlot(index: i));
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(int index) async {
    final source = await _showSourceSheet();
    if (source == null) return;

    final XFile? file = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      maxWidth: 1200,
    );
    if (file != null) {
      setState(() {
        _slots[index] = _UploadSlot(
          index: index,
          file: File(file.path),
          title: _slots[index].title,
          tags: _slots[index].tags,
        );
      });
    }
  }

  Future<ImageSource?> _showSourceSheet() async {
    return showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: const Color(0xFF111111),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36, height: 3,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF333333),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Text(
                'Add Item',
                style: GoogleFonts.playfairDisplay(
                  color: const Color(0xFFE8D5B7),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 16),
              _SheetTile(
                icon: Icons.photo_library_outlined,
                label: 'Choose from library',
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
              _SheetTile(
                icon: Icons.camera_alt_outlined,
                label: 'Take a photo',
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              _SheetTile(
                icon: Icons.close_rounded,
                label: 'Cancel',
                color: const Color(0xFF666666),
                onTap: () => Navigator.pop(context, null),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditSheet(int index) {
    final slot = _slots[index];
    if (slot.file == null) { _pickImage(index); return; }

    final titleCtrl = TextEditingController(text: slot.title);
    final tagsCtrl = TextEditingController(text: slot.tags.join(', '));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF111111),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36, height: 3,
                decoration: BoxDecoration(
                  color: const Color(0xFF333333),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text('Edit Item', style: GoogleFonts.playfairDisplay(
              color: const Color(0xFFE8D5B7), fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 20),
            _DarkField(controller: titleCtrl, hint: 'Item title (e.g. Silk Organza Gown)'),
            const SizedBox(height: 12),
            _DarkField(controller: tagsCtrl, hint: 'Tags, comma separated (e.g. Couture, Evening)'),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _GoldButton(
                    label: 'Save',
                    onTap: () {
                      setState(() {
                        _slots[index] = _UploadSlot(
                          index: index,
                          file: slot.file,
                          title: titleCtrl.text.trim(),
                          tags: tagsCtrl.text.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList(),
                        );
                      });
                      Navigator.pop(context);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                _GhostButton(
                  label: 'Remove',
                  onTap: () {
                    setState(() {
                      _slots[index] = _UploadSlot(index: index);
                    });
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  int get _filledCount => _slots.where((s) => s.file != null).length;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.78,
              ),
              itemCount: _gridSize,
              itemBuilder: (_, i) => _UploadCell(
                slot: _slots[i],
                onTap: () => _showEditSheet(i),
                onAdd: () => _pickImage(i),
              ),
            ),
          ),
          if (_filledCount > 0) _buildPublishBar(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'INVENTORY',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFE8D5B7),
                  letterSpacing: 4,
                ),
              ),
              Text(
                '$_filledCount / $_gridSize',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: const Color(0xFF666666),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Upload pieces to your daily edit',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: const Color(0xFF555555),
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPublishBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: Color(0xFF0A0A0A),
        border: Border(top: BorderSide(color: Color(0xFF1A1A1A), width: 0.5)),
      ),
      child: _GoldButton(
        label: 'Publish $_filledCount ${_filledCount == 1 ? 'Item' : 'Items'} to Edit',
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '$_filledCount items queued for tomorrow\'s edit.',
                style: GoogleFonts.inter(fontSize: 13),
              ),
              backgroundColor: const Color(0xFF1A1A1A),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Upload Cell
// ─────────────────────────────────────────────
class _UploadCell extends StatelessWidget {
  final _UploadSlot slot;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  const _UploadCell({required this.slot, required this.onTap, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: slot.file != null ? onTap : onAdd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: const Color(0xFF0D0D0D),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: slot.file != null
                ? const Color(0xFF2A2A2A)
                : const Color(0xFF1A1A1A),
            width: 0.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: slot.file != null ? _FilledCell(slot: slot) : _EmptyCell(),
        ),
      ),
    );
  }
}

class _EmptyCell extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF2A2A2A), width: 0.5),
          ),
          child: const Icon(Icons.add_rounded, color: Color(0xFF444444), size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          'Add piece',
          style: GoogleFonts.inter(
            fontSize: 10,
            color: const Color(0xFF444444),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _FilledCell extends StatelessWidget {
  final _UploadSlot slot;
  const _FilledCell({required this.slot});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.file(slot.file!, fit: BoxFit.cover),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.75)],
                stops: const [0.5, 1.0],
              ),
            ),
          ),
        ),
        if (slot.title.isNotEmpty)
          Positioned(
            left: 8, right: 8, bottom: 8,
            child: Text(
              slot.title,
              style: GoogleFonts.inter(
                fontSize: 10, color: Colors.white,
                fontWeight: FontWeight.w500, height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        Positioned(
          top: 6, right: 6,
          child: Container(
            width: 22, height: 22,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.55),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.edit_outlined, size: 12, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Supporting data class
// ─────────────────────────────────────────────
class _UploadSlot {
  final int index;
  final File? file;
  final String title;
  final List<String> tags;

  const _UploadSlot({
    required this.index,
    this.file,
    this.title = '',
    this.tags = const [],
  });
}

// ─────────────────────────────────────────────
// Shared UI components
// ─────────────────────────────────────────────
class _SheetTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _SheetTile({required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? const Color(0xFFCCCCCC);
    return ListTile(
      leading: Icon(icon, color: c, size: 20),
      title: Text(label, style: GoogleFonts.inter(color: c, fontSize: 14, letterSpacing: 0.3)),
      onTap: onTap,
      dense: true,
    );
  }
}

class _DarkField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const _DarkField({required this.controller, required this.hint});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: GoogleFonts.inter(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(color: const Color(0xFF555555), fontSize: 14),
        filled: true,
        fillColor: const Color(0xFF1A1A1A),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF2A2A2A), width: 0.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF2A2A2A), width: 0.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE8D5B7), width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }
}

class _GoldButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _GoldButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFE8D5B7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.inter(
              color: Colors.black,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
        ),
      ),
    );
  }
}

class _GhostButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _GhostButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF333333), width: 0.5),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            color: const Color(0xFF888888),
            fontSize: 13,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}