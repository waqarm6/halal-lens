import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/status_style.dart';
import '../../data/models/halal_status.dart';
import '../../data/models/product.dart';
import 'status_widgets.dart';
import 'surface_widgets.dart';

/// Product thumbnail with a stable placeholder that matches the app surface
/// instead of a flash of grey.
class ProductThumb extends StatelessWidget {
  const ProductThumb({
    super.key,
    this.imageUrl,
    this.size = 56,
    this.radius = AppRadius.md,
    this.status,
    this.fit = BoxFit.cover,
  });

  final String? imageUrl;
  final double size;
  final double radius;
  final HalalStatus? status;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final url = imageUrl;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: Container(
          color: c.background,
          child: url == null || url.isEmpty
              ? _placeholder(c)
              : CachedNetworkImage(
                  imageUrl: url,
                  fit: fit,
                  fadeInDuration: const Duration(milliseconds: 180),
                  placeholder: (_, _) => _placeholder(c),
                  errorWidget: (_, _, _) => _placeholder(c),
                ),
        ),
      ),
    );
  }

  Widget _placeholder(AppColors c) => Center(
    child: Icon(Icons.inventory_2_outlined, size: size * 0.4, color: c.muted),
  );
}

/// Status dot used inside dense list rows where a full badge would be noisy.
class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.status, this.size = 12});

  final HalalStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: status.displayLabel,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: status.color(c),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Standard list row for a product: thumbnail, identity, status badge.
class ProductRow extends StatelessWidget {
  const ProductRow({
    super.key,
    required this.product,
    required this.onTap,
    this.trailing,
    this.subtitleOverride,
  });

  final Product product;
  final VoidCallback onTap;
  final Widget? trailing;
  final String? subtitleOverride;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final subtitle =
        subtitleOverride ??
        [
          if (product.brand != null && product.brand!.isNotEmpty) product.brand,
          if (product.quantity != null && product.quantity!.isNotEmpty)
            product.quantity,
        ].whereType<String>().join(' · ');

    return TapScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c.border)),
        ),
        child: Row(
          children: [
            ProductThumb(imageUrl: product.imageSmallUrl, size: 52),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelMedium?.copyWith(color: c.muted),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            trailing ?? StatusBadge(status: product.status, dense: true),
          ],
        ),
      ),
    );
  }
}
