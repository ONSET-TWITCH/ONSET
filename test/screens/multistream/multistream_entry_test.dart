import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a live stream on the low-latency player opens multistream', () {
    final source = File(
      'lib/screens/channel/video/video_overlay.dart',
    ).readAsStringSync().replaceAll(RegExp(r'\s'), '');

    expect(
      source,
      contains(
        'if(videoStorecasefinalIvsVideoStoreivs'
        "whenivs.streamInfo!=null)SheetRow(key:constValueKey('multistream'),",
      ),
    );
    expect(
      source,
      contains('unawaited(openMultistream(screenContext,ivs.streamInfo!));'),
    );
  });

  test('the player shows a multistream button with a one-time tip', () {
    final source = File(
      'lib/screens/channel/video/video_overlay.dart',
    ).readAsStringSync().replaceAll(RegExp(r'\s'), '');

    expect(source, contains('feature:NewFeature.multistream,'));
    expect(source, contains('glyph:PlayerGlyphKind.grid,'));
    expect(
      source,
      contains(
        'if(rewound==null&&(landscape||MediaQuery.sizeOf(context).width-metrics.left-metrics.right-7*44-',
      ),
    );
    expect(
      source,
      contains('settingsStore.markFeatureSeen(NewFeature.multistream.name);'),
    );
    expect(
      source,
      contains('unawaited(openMultistream(context,ivs.streamInfo!));'),
    );
  });

  test('a live card long press offers multistream on Android', () {
    final source = File(
      'lib/screens/home/stream_list/stream_card_parts.dart',
    ).readAsStringSync().replaceAll(RegExp(r'\s'), '');

    expect(
      source,
      contains(
        'onMultistream:Platform.isAndroid?()=>unawaited(openMultistream(context,stream)):null,',
      ),
    );
  });

  test('multistream takes over from the mini player and lets the screen '
      'sleep once no player is left', () {
    final source = File(
      'lib/screens/multistream/multistream_screen.dart',
    ).readAsStringSync().replaceAll(RegExp(r'\s'), '');

    expect(source, contains('context.miniPlayerStore.close();'));
    expect(
      source,
      contains(
        'if(PlaybackFocus.shared.top==null)unawaited(WakelockPlus.disable());',
      ),
    );
  });

  test('every stream of a multistream counts as watched on Twitch', () {
    final source = File(
      'lib/screens/multistream/multistream_screen.dart',
    ).readAsStringSync().replaceAll(RegExp(r'\s'), '');

    expect(
      source,
      contains('finalspadeService=context.read<TwitchSpadeService>();'),
    );
    expect(source, contains('spadeService:spadeService,'));
    expect(
      source,
      contains('enabled:()=>settingsStore.autoClaimChannelPoints,'),
    );
  });
}
