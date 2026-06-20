import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_tokens.dart';

/// Cached network image with a branded gradient fallback (for null/failed URLs)
/// and a shimmer-free solid placeholder while loading.
class NetworkThumbnail extends StatelessWidget {
  final String? url;
  final double radius;
  final BoxFit fit;
  final String? seedText; // used to vary the fallback gradient per item

  const NetworkThumbnail({
    super.key,
    required this.url,
    this.radius = AppRadii.lg,
    this.fit = BoxFit.cover,
    this.seedText,
  });

  @override
  Widget build(BuildContext context) {
    final child = (url == null || url!.isEmpty)
        ? _fallback()
        : CachedNetworkImage(
            imageUrl: url!,
            fit: fit,
            placeholder: (_, __) => Container(color: AppColors.surface1),
            errorWidget: (_, __, ___) => _fallback(),
          );
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: child);
  }

  Widget _fallback() {
    final hue = ((seedText?.hashCode ?? 0) % 360).abs().toDouble();
    final c1 = HSLColor.fromAHSL(1, hue, 0.45, 0.42).toColor();
    final c2 = HSLColor.fromAHSL(1, (hue + 40) % 360, 0.5, 0.3).toColor();
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [c1, c2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(Icons.play_circle_fill_rounded, color: Colors.white70, size: 36),
      ),
    );
  }
}
