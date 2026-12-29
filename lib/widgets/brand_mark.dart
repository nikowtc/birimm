import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Asset paths for the Birimm runtime branding images.
const String kBrandLogoAsset = 'assets/branding/birimm_logo.png';
const String kBrandMarkAsset = 'assets/branding/birimm.png';

/// The Birimm wordmark lockup (`assets/branding/birimm_logo.png`).
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.width = 156,
    this.height,
    this.onDarkPlate = true,
  });

  final double width;
  final double? height;
  final bool onDarkPlate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final resolvedHeight = height ?? width * 0.3;
    final logo = Image.asset(
      kBrandLogoAsset,
      width: width,
      height: resolvedHeight,
      fit: BoxFit.contain,
      alignment: Alignment.center,
      filterQuality: FilterQuality.high,
      semanticLabel: 'Birimm',
    );

    if (!onDarkPlate) return logo;

    return Container(
      width: width + 24,
      height: resolvedHeight + 16,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF14130F),
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: colors.logoPlateBorder),
      ),
      child: logo,
    );
  }
}

/// A compact monogram mark used where a full wordmark would be too wide.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 42, this.onDarkPlate = false});

  final double size;
  final bool onDarkPlate;

  @override
  Widget build(BuildContext context) {
    final mark = Image.asset(
      kBrandMarkAsset,
      width: onDarkPlate ? size * 0.86 : size,
      height: onDarkPlate ? size * 0.86 : size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: 'Birimm',
    );

    if (!onDarkPlate) return mark;

    final colors = context.colors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFF14130F),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: colors.logoPlateBorder),
      ),
      child: mark,
    );
  }
}

/// Compatibility alias for the startup surface.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.width = 240});

  final double width;

  @override
  Widget build(BuildContext context) {
    return BrandLogo(width: width);
  }
}
