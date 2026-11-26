import 'package:flutter/material.dart';

/// The shared Halal Lens brand mark used anywhere the app needs an identity
/// cue. Keeping this image-backed makes the in-app mark match the launcher and
/// store artwork exactly.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 40,
    this.inverted = false,
    this.showBackground = true,
  });

  final double size;
  final bool inverted;
  final bool showBackground;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Halal Lens',
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(size * .24),
          child: Image.asset(
            'assets/brand/app_icon_premium.png',
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
