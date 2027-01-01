import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/screens/home/stream_list/stream_card_parts.dart';

void main() {
  Future<double> widthOf(WidgetTester tester, Widget Function(Widget) around) {
    const label = SizedBox(width: 60, height: 10);
    return tester
        .pumpWidget(MaterialApp(home: around(const OverlayPill(child: label))))
        .then((_) => tester.getSize(find.byType(OverlayPill)).width);
  }

  testWidgets('a pill hugs its label in the middle of a picture', (
    tester,
  ) async {
    expect(await widthOf(tester, (pill) => Center(child: pill)), 76);
  });

  testWidgets('a pill hugs its label in a row it may shrink in', (
    tester,
  ) async {
    expect(
      await widthOf(
        tester,
        (pill) => Center(
          child: Row(children: [Flexible(child: pill)]),
        ),
      ),
      76,
    );
  });

  testWidgets('a pill still gives way to a narrow place', (tester) async {
    expect(
      await widthOf(
        tester,
        (pill) => Center(child: SizedBox(width: 40, child: pill)),
      ),
      40,
    );
  });
}
