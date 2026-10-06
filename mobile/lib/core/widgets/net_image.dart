import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// صورة من الشبكة مع placeholder وأسلوب موحد.
class NetImage extends StatelessWidget {
  const NetImage({super.key, this.url, this.width, this.height, this.radius = 12, this.fit = BoxFit.cover});

  final String? url;
  final double? width;
  final double? height;
  final double radius;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final Widget placeholder = Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.1),
      child: Icon(Icons.image_outlined, color: Theme.of(context).colorScheme.outline, size: 22),
    );

    Widget image;
    if (url == null || url!.isEmpty) {
      image = placeholder;
    } else {
      image = CachedNetworkImage(
        imageUrl: url!,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, __) => placeholder,
        errorWidget: (_, __, ___) => placeholder,
      );
    }

    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: image);
  }
}

/// شبكة اختيار صور من الجهاز لنماذج الإضافة/التعديل.
class ImagePickerGrid extends StatelessWidget {
  const ImagePickerGrid({
    super.key,
    required this.images,
    required this.onAdd,
    required this.onRemove,
    this.maxImages = 6,
  });

  /// الملفات المحلية المختارة (XFile.path).
  final List<String> images;
  final VoidCallback onAdd;
  final ValueChanged<String> onRemove;
  final int maxImages;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final String path in images)
          Stack(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(path),
                  width: 84,
                  height: 84,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 4,
                left: 4,
                child: GestureDetector(
                  onTap: () => onRemove(path),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close_rounded, size: 13, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        if (images.length < maxImages)
          GestureDetector(
            onTap: onAdd,
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.35),
                ),
              ),
              child: const Icon(Icons.add_a_photo_rounded, color: AppColors.accent, size: 26),
            ),
          ),
      ],
    );
  }
}
