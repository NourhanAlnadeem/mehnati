import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/services.dart';
import '../../features/photos/data/photo_repository.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Asks camera or gallery, then returns a small JPEG (or null).
///
/// `maxWidth` and `imageQuality` make the phone shrink and compress the
/// photo before we ever read it: a 4 MB camera photo becomes ~100 KB,
/// which is light on a weak connection and fits in Firestore.
Future<Uint8List?> pickPhoto(BuildContext context) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text(AppStrings.takePhoto),
            onTap: () => Navigator.of(context).pop(ImageSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text(AppStrings.fromGallery),
            onTap: () => Navigator.of(context).pop(ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return null;

  final file = await ImagePicker().pickImage(
    source: source,
    maxWidth: 900,
    maxHeight: 900,
    imageQuality: 55,
  );
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  if (bytes.length > PhotoRepository.maxBytes) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(AppStrings.photoTooBig)));
    }
    return null;
  }
  return bytes;
}

/// Round profile photo, or the first letter of the name when there is none.
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.uid, required this.name, this.radius = 24});

  final String uid;
  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Uint8List?>(
      stream: AppServices.photos.watchAvatar(uid),
      builder: (context, snap) {
        final bytes = snap.data;
        return CircleAvatar(
          radius: radius,
          backgroundColor: AppColors.surfaceMuted,
          backgroundImage: bytes == null ? null : MemoryImage(bytes),
          child: bytes != null
              ? null
              : Text(
                  name.isEmpty ? '؟' : name.characters.first,
                  style: AppTextStyles.title.copyWith(
                    color: AppColors.primary,
                    fontSize: radius * 0.8,
                  ),
                ),
        );
      },
    );
  }
}

/// A square photo thumbnail; tap opens it full screen.
class PhotoThumb extends StatelessWidget {
  const PhotoThumb({super.key, required this.bytes, this.size = 88, this.onDelete});

  final Uint8List bytes;
  final double size;

  /// Shows a small × button (for the owner).
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => Scaffold(
                backgroundColor: Colors.black,
                appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
                body: Center(child: InteractiveViewer(child: Image.memory(bytes))),
              ),
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Image.memory(bytes, width: size, height: size, fit: BoxFit.cover),
          ),
        ),
        if (onDelete != null)
          PositionedDirectional(
            top: 2,
            end: 2,
            child: InkWell(
              onTap: onDelete,
              child: const CircleAvatar(
                radius: 12,
                backgroundColor: Colors.black54,
                child: Icon(Icons.close, size: 16, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }
}

/// Dashed "add photo" tile (Figma «رفع الهوية» / «صور أو لقطات»).
class AddPhotoTile extends StatelessWidget {
  const AddPhotoTile({super.key, required this.label, required this.onTap, this.size = 88});

  final String label;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        width: size * 1.4,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.primary),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.photo_camera_outlined, color: AppColors.primary),
            const SizedBox(height: AppSpacing.xs),
            Text(label, style: AppTextStyles.caption, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
