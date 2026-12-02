import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orchids/core/widgets/fade_animation.dart';

double _opacity(WidgetTester tester) =>
    tester.widget<Opacity>(find.byType(Opacity)).opacity;

void main() {
  testWidgets('fades the child from 0 to 1 over the default 3 seconds',
      (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: FadeAnimation(child: Text('hello')),
      ),
    );

    expect(find.text('hello'), findsOneWidget);
    expect(_opacity(tester), 0);

    await tester.pump(const Duration(milliseconds: 1500));
    expect(_opacity(tester), inExclusiveRange(0, 1));

    await tester.pump(const Duration(milliseconds: 1500));
    expect(_opacity(tester), 1);
  });

  testWidgets('respects custom begin, end and duration', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: FadeAnimation(
          begin: 0.2,
          end: 0.6,
          duration: Duration(milliseconds: 100),
          child: SizedBox(),
        ),
      ),
    );

    expect(_opacity(tester), closeTo(0.2, 1e-9));
    await tester.pumpAndSettle();
    expect(_opacity(tester), closeTo(0.6, 1e-9));
  });
}
