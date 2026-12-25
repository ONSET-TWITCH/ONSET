import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/screens/channel/video/ivs_surface.dart';

void main() {
  testWidgets(
    'Android draws the IVS player into a texture',
    (tester) async {
      await tester.pumpWidget(const IvsSurface(id: 7));

      expect(tester.widget<Texture>(find.byType(Texture)).textureId, 7);
      expect(find.byType(UiKitView), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('iOS shows the IVS player in its native view, and taps reach '
      'the player controls', (tester) async {
    var taps = 0;

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: GestureDetector(
          onTap: () => taps++,
          child: const IvsSurface(id: 7),
        ),
      ),
    );

    final view = tester.widget<UiKitView>(find.byType(UiKitView));
    expect(view.viewType, IvsSurface.viewType);
    expect(view.creationParams, {'id': 7});
    expect(find.byType(Texture), findsNothing);

    await tester.tap(find.byType(IvsSurface), warnIfMissed: false);
    expect(taps, 1);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
