import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:campus_life/theme/typography.dart';

void main() {
  testWidgets('Bundled fonts render Persian, numerals and mixed scripts', (
    tester,
  ) async {
    await tester.runAsync(() async {
      for (final family in ['B Nazanin', 'Inter']) {
        final directory = family == 'Inter' ? 'inter' : 'b_nazanin';
        final filename = family == 'Inter' ? 'Inter' : 'BNazanin';
        final loader = FontLoader(family);
        for (final weight in ['Regular', 'Bold']) {
          loader.addFont(
            rootBundle.load('assets/fonts/$directory/$filename-$weight.ttf'),
          );
        }
        await loader.load();
      }
    });

    final boundary = GlobalKey();
    final persian = CampusTypography.forLocale(const Locale('fa'));
    final english = CampusTypography.forLocale(const Locale('en'));
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: Center(
          child: RepaintBoundary(
            key: boundary,
            child: Container(
              width: 412,
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'مدیریت زندگی دانشجویی',
                    style: persian.displayLarge!.copyWith(color: Colors.black),
                  ),
                  for (final weight in [FontWeight.w400, FontWeight.w700]) ...[
                    Text(
                      'سلام، زندگی دانشجویی • ۰۱۲۳۴۵۶۷۸۹\n'
                      'دوشنبه ۱۹ آبان ۱۴۰۵ • ساعت ۲۳:۵۹',
                      style: persian.headlineMedium!.copyWith(
                        fontWeight: weight,
                        color: Colors.black,
                      ),
                    ),
                    Text.rich(
                      const TextSpan(
                        children: [
                          TextSpan(text: 'تمرین سوم: '),
                          TextSpan(
                            text: 'AVL / CampusLife 2026',
                            style: TextStyle(fontFamily: 'Inter'),
                          ),
                          TextSpan(text: ' • مهلت ۲۵ آبان'),
                        ],
                      ),
                      style: persian.bodyLarge!.copyWith(
                        fontWeight: weight,
                        color: Colors.black,
                      ),
                    ),
                    Text(
                      'CampusLife • Deadline 23:59 • 0123456789',
                      textDirection: TextDirection.ltr,
                      style: english.bodyLarge!.copyWith(
                        fontWeight: weight,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Text(
                    'ذخیره محلی • Local storage • ۱۴۰۵',
                    style: persian.bodyMedium!.copyWith(color: Colors.black),
                  ),
                  Text(
                    'زیرنویس • Caption • ۰۱۲۳۴۵۶۷۸۹',
                    style: persian.bodySmall!.copyWith(color: Colors.black),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    await tester.runAsync(() async {
      final image =
          await (boundary.currentContext!.findRenderObject()
                  as RenderRepaintBoundary)
              .toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final output = File('.scratch/campus-life/typography-specimen.png');
      await output.parent.create(recursive: true);
      await output.writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  });
}
