import 'package:flutter/material.dart';
import 'package:rc_comic_app/core/theme/app_colors.dart';

/// Reusable dark wireframe image slot that renders a local asset or network
/// image when [imagePath] is valid, and falls back to an empty `#1A1A1A`
/// slot with a 1px `#333333` border and centered icon otherwise.
class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({
    super.key,
    this.imagePath,
    this.width,
    this.height,
    this.aspectRatio,
    this.borderRadius = 8.0,
    this.fit = BoxFit.cover,
    this.placeholderIcon = Icons.image_outlined,
    this.iconSize = 28.0,
    this.iconColor,
    this.backgroundColor = AppColors.placeholderFill,
    this.borderColor = AppColors.border,
  });

  /// Local asset path (e.g. `assets/images/rc_logo.png`) or `http`/`https` URL.
  final String? imagePath;
  final double? width;
  final double? height;
  final double? aspectRatio;
  final double borderRadius;
  final BoxFit fit;
  final IconData placeholderIcon;
  final double iconSize;
  final Color? iconColor;
  final Color backgroundColor;
  final Color borderColor;

  bool _isNetworkUrl(String path) {
    final uri = Uri.tryParse(path);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  Widget _buildEmptySlot() {
    return Center(
      child: Icon(
        placeholderIcon,
        size: iconSize,
        color: iconColor ?? AppColors.textSecondary.withValues(alpha: 0.6),
      ),
    );
  }

  Widget _buildContent() {
    final trimmed = imagePath?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return _buildEmptySlot();
    }

    if (_isNetworkUrl(trimmed)) {
      return Image.network(
        trimmed,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            return child;
          }
          return _buildEmptySlot();
        },
        errorBuilder: (context, error, stackTrace) => _buildEmptySlot(),
      );
    }

    return Image.asset(
      trimmed,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) => _buildEmptySlot(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);

    final box = Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: radius,
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: borderColor, width: 1),
      ),
      child: _buildContent(),
    );

    if (aspectRatio != null) {
      return AspectRatio(
        aspectRatio: aspectRatio!,
        child: box,
      );
    }
    return box;
  }
}
