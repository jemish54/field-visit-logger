import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme.dart';

/// Optional shop-front photo: an inviting empty slot, or a preview with
/// Retake / Remove.
class PhotoField extends StatelessWidget {
  const PhotoField({super.key, required this.path, required this.onChanged});

  /// Picked file (temporary until the visit is saved).
  final String? path;
  final ValueChanged<String?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from library'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      // Downsized at capture: plenty for a shop front, light on weak signal.
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 70,
      );
      if (picked != null) onChanged(picked.path);
    } on PlatformException {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            source == ImageSource.camera
                ? 'Camera unavailable. Try the library.'
                : 'Could not open your photos.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.field;
    final path = this.path;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: c.hairline),
    );

    if (path == null) {
      return Material(
        color: c.card,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: () => _pick(context),
          child: SizedBox(
            height: 72,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_a_photo_outlined, color: c.muted),
                const SizedBox(width: 10),
                Text(
                  'Add shop-front photo',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(color: c.muted),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        children: [
          Image.file(
            File(path),
            height: 180,
            width: double.infinity,
            fit: BoxFit.cover,
            cacheWidth: 1000,
          ),
          Positioned(
            right: 8,
            top: 8,
            child: IconButton.filled(
              tooltip: 'Remove photo',
              style: IconButton.styleFrom(backgroundColor: Colors.black54),
              icon: const Icon(Icons.close_rounded, color: Colors.white),
              onPressed: () => onChanged(null),
            ),
          ),
          Positioned(
            right: 8,
            bottom: 8,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                backgroundColor: Colors.black54,
                foregroundColor: Colors.white,
              ),
              onPressed: () => _pick(context),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retake'),
            ),
          ),
        ],
      ),
    );
  }
}
