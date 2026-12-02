import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orchids/core/widgets/leave_space_widget.dart';

void main() {
  testWidgets('renders an empty SizedBox with the given height',
      (tester) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Column(children: [LeaveSpaceWidget(24)]),
      ),
    );

    final box = tester.widget<SizedBox>(
      find.descendant(
        of: find.byType(LeaveSpaceWidget),
        matching: find.byType(SizedBox),
      ),
    );
    expect(box.height, 24);
    expect(box.width, isNull);
    expect(box.child, isNull);
    expect(tester.getSize(find.byType(LeaveSpaceWidget)).height, 24);
  });
}
