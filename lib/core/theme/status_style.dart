import 'package:flutter/material.dart';

import '../../data/models/halal_status.dart';
import '../../data/models/product.dart';
import 'app_colors.dart';

/// How much the app trusts a given result, expressed in human language rather
/// than an unexplained percentage.
enum ResultConfidence {
  verified(
    'Verified',
    'A halal certification label is present on the product.',
  ),
  labelOnly(
    'Label only',
    'Based on the ingredient list and labels on record - always check the packaging.',
  ),
  needsReview(
    'Needs review',
    'Some ingredients could not be resolved, so the result is uncertain.',
  ),
  unavailable(
    'No data',
    'There is no ingredient list on record for this product yet.',
  );

  const ResultConfidence(this.label, this.explanation);

  final String label;
  final String explanation;

  static ResultConfidence forProduct(Product product) {
    if (product.halal?.verifiedCertification == true) {
      return ResultConfidence.verified;
    }
    return switch (product.status) {
      HalalStatus.unknown => ResultConfidence.unavailable,
      HalalStatus.doubtful => ResultConfidence.needsReview,
      _ => ResultConfidence.labelOnly,
    };
  }
}

/// Single source of truth for how each halal status is presented.
///
/// Every status carries a text label and an icon as well as a colour, so the
/// meaning survives greyscale and colour-blind viewing.
extension HalalStatusStyle on HalalStatus {
  String get displayLabel => switch (this) {
    HalalStatus.halal => 'Halal',
    HalalStatus.doubtful => 'Mushbooh',
    HalalStatus.haram => 'Haram',
    HalalStatus.unknown => 'Not found',
  };

  /// Short qualifier shown under the headline status.
  String get qualifier => switch (this) {
    HalalStatus.halal => 'No pork or alcohol listed',
    HalalStatus.doubtful => 'Needs review',
    HalalStatus.haram => 'Pork or alcohol listed',
    HalalStatus.unknown => 'No ingredients on record',
  };

  /// One-line meaning of the status, used where the full rationale would be
  /// too long (additive notes, compact cards).
  String get labelMeaning => switch (this) {
    HalalStatus.halal => 'No pork or alcohol found in the listed ingredients.',
    HalalStatus.doubtful =>
      'An ingredient source is unclear, so the packaging must be checked.',
    HalalStatus.haram => 'Pork or alcohol appears in the listed ingredients.',
    HalalStatus.unknown =>
      'No ingredient list is available, so nothing can be concluded.',
  };

  IconData get icon => switch (this) {
    HalalStatus.halal => Icons.check_circle_outline,
    HalalStatus.doubtful => Icons.error_outline,
    HalalStatus.haram => Icons.block_outlined,
    HalalStatus.unknown => Icons.help_outline,
  };

  Color color(AppColors c) => switch (this) {
    HalalStatus.halal => c.action,
    HalalStatus.doubtful => c.review,
    HalalStatus.haram => c.harm,
    HalalStatus.unknown => c.muted,
  };

  Color softColor(AppColors c) => switch (this) {
    HalalStatus.halal => c.softAction,
    HalalStatus.doubtful => c.softReview,
    HalalStatus.haram => c.softHarm,
    HalalStatus.unknown => c.border,
  };
}
