import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:tangrao/features/setting/widgets/quick_note_icons.dart';

/// Builds an image widget for a group [path] (bundled asset or uploaded file).
///
/// When [size] is `null` the image expands to fill its parent's constraints.
Widget buildGroupImage(String path, {double? size, BoxFit fit = BoxFit.cover}) {
  final isSvg = path.toLowerCase().endsWith('.svg');
  final isAsset = path.startsWith('assets/');
  final w = size;
  final h = size;

  if (isSvg) {
    if (isAsset) {
      return w == null
          ? SvgPicture.asset(path, fit: fit)
          : SvgPicture.asset(path, width: w, height: h, fit: fit);
    }
    return w == null
        ? SvgPicture.file(File(path), fit: fit)
        : SvgPicture.file(File(path), width: w, height: h, fit: fit);
  }

  if (isAsset) {
    return w == null
        ? Image.asset(path, fit: fit)
        : Image.asset(path, width: w, height: h, fit: fit);
  }
  return w == null
      ? Image.file(File(path), fit: fit)
      : Image.file(File(path), width: w, height: h, fit: fit);
}

/// Renders a group's avatar: a custom image (bundled asset or uploaded file)
/// when [imagePath] is set, otherwise the icon identified by [iconKey].
class GroupAvatar extends StatelessWidget {
  /// Icon key from the quick-note icon catalog (e.g. `lucide:home`, `svg:netflix`).
  final String? iconKey;

  /// Image source: an asset path (`assets/group_images/food.svg`) or an
  /// absolute file path for an uploaded image.
  final String? imagePath;

  final double size;
  final double? iconSize;
  final Color? iconColor;
  final Color? backgroundColor;
  final BoxFit fit;
  final double borderRadius;

  const GroupAvatar({
    super.key,
    this.iconKey,
    this.imagePath,
    this.size = 40,
    this.iconSize,
    this.iconColor,
    this.backgroundColor,
    this.fit = BoxFit.cover,
    this.borderRadius = 10,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (imagePath != null && imagePath!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          width: size,
          height: size,
          color: backgroundColor,
          child: buildGroupImage(imagePath!, size: size, fit: fit),
        ),
      );
    }

    final effectiveIconSize = iconSize ?? size * 0.55;
    final effectiveIconColor = iconColor ?? theme.colorScheme.primary;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child:
            buildQuickNoteIcon(
              iconKey,
              size: effectiveIconSize,
              color: effectiveIconColor,
            ) ??
            Icon(
              Icons.category_outlined,
              size: effectiveIconSize,
              color: effectiveIconColor,
            ),
      ),
    );
  }
}
