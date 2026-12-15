import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/screens/vod/widgets/video_card_layout.dart';
import 'package:onset/screens/vod/widgets/video_glyph.dart';
import 'package:onset/utils/image_size.dart';

void main() {
  testWidgets('shows the fallback, chips, lines and taps through', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: VideoCardLayout(
            thumbnailUrl: null,
            fallback: (glyph: VideoGlyphKind.clip, label: 'Processing'),
            lengthLabel: '0:30',
            topChips: const [VideoCardChip(child: Text('1.2K views'))],
            title: 'A clip',
            subtitle: 'Just Chatting',
            details: '3 days ago',
            footer: const Text('Clipped by someone'),
            onTap: () => taps++,
          ),
        ),
      ),
    );

    expect(find.text('Processing'), findsOneWidget);
    for (final text in [
      '0:30',
      '1.2K views',
      'A clip',
      'Just Chatting',
      '3 days ago',
      'Clipped by someone',
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }

    await tester.tap(find.text('A clip'));
    expect(taps, 1);
  });

  testWidgets('a thumbnail fills its picture whatever the image size', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    addTearDown(PaintingBinding.instance.imageCache.clear);

    Widget card(String? url, {required bool tile}) => MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: tile ? 340 : 600,
            child: VideoCardLayout(
              thumbnailUrl: url,
              fallback: (glyph: VideoGlyphKind.camera, label: 'Processing'),
              lengthLabel: '6:50',
              title: 'Temps fort : 58',
              tile: tile,
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    const sizes = [(640, 360), (160, 90), (64, 16), (16, 64), (2000, 200)];
    final images = (await tester.runAsync(() async {
      return [
        for (final (width, height) in sizes)
          await createTestImage(width: width, height: height),
      ];
    }))!;
    addTearDown(() {
      for (final image in images) {
        image.dispose();
      }
    });

    for (final tile in [true, false]) {
      await tester.pumpWidget(card(null, tile: tile));
      final box = tester.getSize(find.byType(AspectRatio));
      for (final (i, (width, height)) in sizes.indexed) {
        final url =
            'https://static-cdn.jtvnw.net/cf_vods/a/b//thumb/'
            'thumb$width-$height-$tile.jpg';
        final image = images[i];
        final key = await ResizeImage(
          CachedNetworkImageProvider(url),
          width: imagePixelWidth(box.width, 2),
        ).obtainKey(ImageConfiguration.empty);
        PaintingBinding.instance.imageCache.putIfAbsent(
          key,
          () => OneFrameImageStreamCompleter(
            SynchronousFuture(ImageInfo(image: image.clone())),
          ),
        );
        await tester.pumpWidget(card(url, tile: tile));
        await tester.pump();

        final reason = '${width}x$height, tile: $tile';
        final raw = find.byType(RawImage);
        expect(raw, findsOneWidget, reason: reason);
        expect(tester.widget<RawImage>(raw).fit, BoxFit.cover, reason: reason);
        expect(tester.getSize(raw), box, reason: reason);
        expect(
          tester.getTopLeft(raw),
          tester.getTopLeft(find.byType(AspectRatio)),
          reason: reason,
        );
        expect(
          tester.renderObject(raw),
          paints..something((method, arguments) {
            if (method != #drawImageRect) return false;
            final destination = arguments[2] as Rect;
            if (destination.left > 0.01 ||
                destination.top > 0.01 ||
                destination.right < box.width - 0.01 ||
                destination.bottom < box.height - 0.01) {
              throw 'the image covers $destination, not the whole $box';
            }
            return true;
          }),
          reason: reason,
        );
      }
    }
  });
}
