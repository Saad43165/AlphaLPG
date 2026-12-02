import 'dart:ui' as ui;

import 'package:alpha_ui/alpha_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the report card renders and can be captured as a picture', (
    tester,
  ) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        theme: Brand.theme(Brightness.light),
        home: Scaffold(
          body: SingleChildScrollView(
            child: RepaintBoundary(
              key: key,
              child: const ReportPaper(
                logo: SizedBox(width: 40),
                data: ReportCardData(
                  title: 'Sales report',
                  period: 'Today',
                  tiles: [('Orders', '12'), ('Sales', 'Rs 40,000')],
                  sections: [
                    (
                      'Top products',
                      [
                        ('11.8kg Gas Cylinder', '× 9'),
                        ('6kg Gas Cylinder', '× 3'),
                      ],
                    ),
                  ],
                  footer: 'Alpha LPG',
                ),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Sales report'), findsOneWidget);
    expect(find.text('Rs 40,000'), findsOneWidget);
    expect(find.text('TOP PRODUCTS'), findsOneWidget);
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      expect(bytes!.lengthInBytes, greaterThan(1000));
      expect(image.width, 720);
    });
  });
}
