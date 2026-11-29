import 'package:alpha_ui/alpha_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('motion widgets settle on their final state', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: Brand.theme(Brightness.light),
        home: Scaffold(
          body: Column(
            children: [
              const FadeSlideIn(index: 3, child: Text('hello')),
              const Pressable(child: Text('press')),
              AnimatedCount(value: 1250, format: (v) => 'Rs. $v'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('hello'), findsOneWidget);
    expect(find.text('Rs. 1250'), findsOneWidget);
    // Pressing does not break anything.
    final g = await tester.startGesture(tester.getCenter(find.text('press')));
    await tester.pump(const Duration(milliseconds: 150));
    await g.up();
    await tester.pumpAndSettle();
    expect(find.text('press'), findsOneWidget);
  });

  testWidgets('reduced motion shows everything straight away', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const FadeSlideIn(child: Text('now')),
              AnimatedCount(value: 5, format: (v) => '$v items'),
            ],
          ),
        ),
      ),
    );
    expect(find.text('now'), findsOneWidget);
    expect(find.text('5 items'), findsOneWidget);
  });
}
