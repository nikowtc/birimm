import 'package:calc2/theme/app_theme.dart';
import 'package:calc2/widgets/brand_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('BrandLogo and BrandMark load bundled branding assets', (
    tester,
  ) async {
    final logoBytes = await rootBundle.load(kBrandLogoAsset);
    final markBytes = await rootBundle.load(kBrandMarkAsset);
    expect(logoBytes.lengthInBytes, greaterThan(0));
    expect(markBytes.lengthInBytes, greaterThan(0));

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const Scaffold(
          body: Column(
            children: [
              BrandLogo(width: 146),
              BrandMark(size: 42),
              BrandWordmark(width: 180),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(BrandLogo), findsNWidgets(2));
    expect(find.byType(BrandMark), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
