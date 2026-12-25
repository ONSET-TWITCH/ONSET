import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/apis/base_api_client.dart';
import 'package:onset/models/clip.dart';
import 'package:onset/models/profile_edit.dart';
import 'package:onset/screens/clips/clip_trim_screen.dart';
import 'package:onset/screens/clips/stores/clip_trim_store.dart';

import '../../helpers/fake_clip_backend.dart';
import '../../helpers/l10n.dart';

const _source = ClipSource(
  title: 'What a play',
  url: 'https://d1ndex63qxojbr.cloudfront.net/r/1080.mp4',
  length: 30,
);

void main() {
  late FakeClipBackend backend;
  late List<double> published;
  late AccountEditResult<String> answer;

  setUp(() {
    backend = FakeClipBackend();
    published = [];
    answer = const AccountEditResult(AccountEditOutcome.done, value: 'slug');
  });

  Future<ClipTrimStore> pump(
    WidgetTester tester, {
    Future<ClipSource> Function()? load,
    Locale locale = const Locale('en'),
  }) async {
    final store = ClipTrimStore(
      backend: backend,
      loadSource: load ?? () async => _source,
      publishCut: (title, offset, duration) async {
        published
          ..add(offset)
          ..add(duration);
        return answer;
      },
    );
    await pumpLocalized(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<bool>(
                  builder: (_) => ClipTrimScreen(store: store),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      locale: locale,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    backend.durationController.add(const Duration(seconds: 30));
    await tester.pump();
    return store;
  }

  testWidgets('shows the clip, the selection and its length', (tester) async {
    await pump(tester);

    expect(find.text('Trim clip'), findsOneWidget);
    expect(find.byKey(const ValueKey('fake-video-false')), findsOneWidget);
    expect(find.text('30.0 s'), findsOneWidget);
    expect(find.text('0:00'), findsOneWidget);
    expect(find.text('0:30'), findsOneWidget);
    expect(find.byKey(ClipTrimScreen.startHandleKey), findsOneWidget);
    expect(find.byKey(ClipTrimScreen.endHandleKey), findsOneWidget);
  });

  double perSecond(WidgetTester tester) =>
      (tester.getCenter(find.byKey(ClipTrimScreen.selectionKey)).dx -
          tester.getTopLeft(find.byKey(ClipTrimScreen.selectionKey)).dx) /
      15;

  testWidgets('both handles can be grabbed with the whole clip selected', (
    tester,
  ) async {
    final store = await pump(tester);
    final second = perSecond(tester);

    await tester.drag(
      find.byKey(ClipTrimScreen.startHandleKey),
      Offset(second * 4, 0),
    );
    await tester.pump();
    expect(store.start, closeTo(4, 0.5));

    await tester.drag(
      find.byKey(ClipTrimScreen.endHandleKey),
      Offset(-second * 10, 0),
    );
    await tester.pump();
    expect(store.end, closeTo(20, 0.5));
    expect(find.text('${store.length.toStringAsFixed(1)} s'), findsOneWidget);
  });

  testWidgets('dragging the selection moves it whole', (tester) async {
    final store = await pump(tester);
    final second = perSecond(tester);
    store.setEnd(10);
    await tester.pump();

    await tester.drag(
      find.byKey(ClipTrimScreen.selectionKey),
      Offset(second * 9, 0),
    );
    await tester.pump();

    expect(store.start, closeTo(9, 0.5));
    expect(store.length, closeTo(10, 0.01));
  });

  testWidgets('a screen reader trims second by second', (tester) async {
    final store = await pump(tester);
    SemanticsProperties of(Key key) => tester
        .widget<Semantics>(
          find
              .ancestor(of: find.byKey(key), matching: find.byType(Semantics))
              .first,
        )
        .properties;

    final start = of(ClipTrimScreen.startHandleKey);
    expect(start.value, '0:00');
    start.onIncrease!();
    expect(store.start, 1);

    of(ClipTrimScreen.endHandleKey).onDecrease!();
    expect(store.end, 29);
    await tester.pump();

    of(ClipTrimScreen.selectionKey).onIncrease!();
    expect((store.start, store.end), (2.0, 30.0));
  });

  testWidgets('a screen reader is offered no step past the clip', (
    tester,
  ) async {
    final store = await pump(tester);
    SemanticsProperties of(Key key) => tester
        .widget<Semantics>(
          find
              .ancestor(of: find.byKey(key), matching: find.byType(Semantics))
              .first,
        )
        .properties;

    expect(of(ClipTrimScreen.startHandleKey).onDecrease, isNull);
    expect(of(ClipTrimScreen.startHandleKey).onIncrease, isNotNull);
    expect(of(ClipTrimScreen.endHandleKey).onIncrease, isNull);
    expect(of(ClipTrimScreen.endHandleKey).increasedValue, '0:30');
    expect(of(ClipTrimScreen.selectionKey).onIncrease, isNull);
    expect(of(ClipTrimScreen.selectionKey).onDecrease, isNull);

    store.setEnd(5);
    await tester.pump();
    expect(of(ClipTrimScreen.startHandleKey).onIncrease, isNull);
    expect(of(ClipTrimScreen.endHandleKey).onDecrease, isNull);
    expect(of(ClipTrimScreen.selectionKey).increasedValue, '0:01 – 0:06');
  });

  testWidgets('the end reads like the length on a slightly short video', (
    tester,
  ) async {
    await pump(tester);
    backend.durationController.add(const Duration(milliseconds: 29995));
    await tester.pump();

    expect(find.text('30.0 s'), findsOneWidget);
    expect(find.text('0:30'), findsOneWidget);
  });

  testWidgets('the handles are easy to grab', (tester) async {
    await pump(tester);

    for (final key in [
      ClipTrimScreen.startHandleKey,
      ClipTrimScreen.endHandleKey,
    ]) {
      expect(tester.getSize(find.byKey(key)).width, greaterThanOrEqualTo(44));
    }
  });

  testWidgets('publishing saves the cut and closes the editor', (tester) async {
    await pump(tester);

    await tester.tap(find.byKey(ClipTrimScreen.publishKey));
    await tester.pumpAndSettle();

    expect(published, [0, 30]);
    expect(find.byType(ClipTrimScreen), findsNothing);
    expect(find.text('Your clip was published.'), findsOneWidget);
  });

  testWidgets('a refusal stays in the editor and says so', (tester) async {
    answer = const AccountEditResult(AccountEditOutcome.refused);
    await pump(tester);

    await tester.tap(find.byKey(ClipTrimScreen.publishKey));
    await tester.pumpAndSettle();

    expect(find.byType(ClipTrimScreen), findsOneWidget);
    expect(
      find.text('Twitch couldn’t save the trim. Try again.'),
      findsOneWidget,
    );
  });

  testWidgets('no video yet, a clear message and no player', (tester) async {
    await pump(tester, load: () async => throw const ApiException('none'));

    expect(
      find.text(
        'Couldn’t open this clip. Twitch may still be preparing it: try again in a moment.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(ClipTrimScreen.trackKey), findsNothing);
  });

  testWidgets('in French', (tester) async {
    await pump(tester, locale: const Locale('fr'));

    expect(find.text('Découper le clip'), findsOneWidget);
    expect(find.text('30,0\u00a0s'), findsOneWidget);
    expect(find.text('Publier'), findsOneWidget);
  });

  testWidgets('leaving releases the player', (tester) async {
    await pump(tester);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(ClipTrimScreen), findsNothing);
    expect(backend.disposed, isTrue);
  });

  testWidgets('a refusal from Twitch shows Twitch’s reason', (tester) async {
    answer = const AccountEditResult(
      AccountEditOutcome.refused,
      code: 'not allowed',
    );
    await pump(tester);

    await tester.tap(find.byKey(ClipTrimScreen.publishKey));
    await tester.pumpAndSettle();

    expect(find.text('Twitch refused: not allowed'), findsOneWidget);
  });

  testWidgets('a clip too old to trim says so plainly', (tester) async {
    answer = const AccountEditResult(
      AccountEditOutcome.refused,
      code: 'EDITING_WINDOW_EXPIRED',
    );
    await pump(tester);

    await tester.tap(find.byKey(ClipTrimScreen.publishKey));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'This clip is too old to trim: Twitch only allows it shortly after the clip is made.',
      ),
      findsOneWidget,
    );
  });

  for (final (name, size) in [
    ('tablet landscape', const Size(1280, 800)),
    ('phone', const Size(390, 844)),
    ('tablet portrait', const Size(800, 1280)),
    ('phone landscape', const Size(844, 390)),
  ]) {
    testWidgets('on a $name the video, the timeline and publishing all fit', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pump(tester);

      final screen = Offset.zero & size;
      for (final key in [
        ClipTrimScreen.trackKey,
        if (name != 'phone landscape') ClipTrimScreen.publishKey,
      ]) {
        expect(
          screen.contains(tester.getCenter(find.byKey(key))),
          isTrue,
          reason: '$key',
        );
      }
      expect(
        tester.getSize(find.byKey(const ValueKey('fake-video-false'))).height,
        lessThan(size.height * 0.6),
      );
    });
  }

  testWidgets('the tablet layout stays put while the keyboard is open', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump();
    tester.view.viewInsets = const FakeViewPadding(bottom: 360);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(
      tester.testTextInput.hasAnyClients,
      isTrue,
      reason: 'the title keeps focus',
    );
  });

  for (final (name, outcome, code, text) in const [
    (
      'a Twitch failure',
      AccountEditOutcome.failed,
      'service error',
      'Twitch refused: service error',
    ),
    (
      'an ended session',
      AccountEditOutcome.signedOut,
      null,
      'Log in again to publish your clip.',
    ),
    (
      'an integrity refusal',
      AccountEditOutcome.integrityRefused,
      null,
      'Twitch refused this change from the app. Make it on twitch.tv instead.',
    ),
  ]) {
    testWidgets('$name is told apart from the others', (tester) async {
      answer = AccountEditResult(outcome, code: code);
      await pump(tester);

      await tester.tap(find.byKey(ClipTrimScreen.publishKey));
      await tester.pumpAndSettle();

      expect(find.text(text), findsOneWidget);
    });
  }
}
