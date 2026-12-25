import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:onset/apis/base_api_client.dart';
import 'package:onset/models/clip.dart';
import 'package:onset/models/profile_edit.dart';
import 'package:onset/screens/clips/stores/clip_trim_store.dart';

import '../../../helpers/fake_clip_backend.dart';

const _source = ClipSource(
  title: 'What a play',
  url: 'https://d1ndex63qxojbr.cloudfront.net/r/1080.mp4',
  length: 30,
);

void main() {
  late FakeClipBackend backend;
  late List<({String title, double offset, double duration})> published;
  late AccountEditResult<String> answer;

  setUp(() {
    backend = FakeClipBackend();
    published = [];
    answer = const AccountEditResult(AccountEditOutcome.done, value: 'slug');
  });

  ClipTrimStore store({Future<ClipSource> Function()? load}) => ClipTrimStore(
    backend: backend,
    loadSource: load ?? () async => _source,
    publishCut: (title, offset, duration) async {
      published.add((title: title, offset: offset, duration: duration));
      return answer;
    },
  );

  Future<ClipTrimStore> loaded() async {
    final trim = store();
    await trim.load();
    backend.durationController.add(const Duration(milliseconds: 30016));
    return trim;
  }

  test('opens the clip, all of it selected', () async {
    final trim = await loaded();

    expect(trim.status, ClipTrimStatus.ready);
    expect(trim.title, 'What a play');
    expect((trim.start, trim.end), (0.0, 30.0));
    expect(trim.clipLength, 30.016);
    expect(backend.opened.single.url, _source.url);
    expect(backend.opened.single.start, Duration.zero);
  });

  test('a clip Twitch does not give is unavailable', () async {
    final trim = store(load: () async => throw const ApiException('none'));
    await trim.load();

    expect(trim.status, ClipTrimStatus.unavailable);
    expect(backend.opened, isEmpty);
  });

  test('untouched, the whole clip is published from its own start', () async {
    final trim = await loaded();
    await trim.publish();

    expect((published.single.offset, published.single.duration), (0.0, 30.0));
  });

  test(
    'a video a little shorter than Twitch says ends where it ends',
    () async {
      final trim = store();
      await trim.load();
      backend.durationController.add(const Duration(milliseconds: 29995));

      expect(trim.end, 29.995);
      trim.setEnd(40);
      expect(trim.end, 29.995);
    },
  );

  test('the selection plays in a loop, one seek per lap', () async {
    final trim = await loaded();
    trim
      ..setStart(5)
      ..setEnd(20);
    backend
      ..playingController.add(true)
      ..calls.clear();

    backend.positionController.add(const Duration(seconds: 10));
    expect(trim.position, 10);
    expect(backend.calls, isEmpty);

    backend.positionController
      ..add(const Duration(seconds: 20))
      ..add(const Duration(milliseconds: 20100));
    expect(backend.calls, ['seek 5000']);

    backend.positionController
      ..add(const Duration(seconds: 5))
      ..add(const Duration(seconds: 20));
    expect(backend.calls, ['seek 5000', 'seek 5000']);
  });

  test('a selection up to the last frame loops too', () async {
    final trim = await loaded();
    trim.setStart(10);
    backend.calls.clear();

    backend.completedController.add(false);
    await pumpEventQueue();
    expect(backend.calls, isEmpty);

    backend.completedController.add(true);
    await pumpEventQueue();

    expect(backend.calls, ['seek 10000', 'play']);
  });

  test('play starts over when the preview is parked on the end', () async {
    final trim = await loaded();
    trim
      ..setStart(10)
      ..setEnd(200);
    backend.calls.clear();

    await trim.togglePlay();
    expect(backend.calls, ['seek 10000', 'play']);

    backend
      ..positionController.add(const Duration(seconds: 12))
      ..calls.clear();
    await trim.togglePlay();
    expect(backend.calls, ['play']);
  });

  test('a start chosen before the real length is known still leaves 5 '
      'seconds', () async {
    final trim = store();
    await trim.load();
    trim.setStart(25);
    backend.durationController.add(const Duration(milliseconds: 29995));
    await trim.publish();

    expect(published.single.offset, 24.995);
    expect(published.single.duration, 5.0);
  });

  test('paused on the end frame, it stays there', () async {
    final trim = await loaded();
    backend.calls.clear();

    trim.setEnd(25);
    backend.positionController.add(const Duration(seconds: 25));

    expect(backend.calls, ['seek 25000']);
  });

  test('a handle pauses the preview to show its frame', () async {
    final trim = await loaded();
    backend
      ..playingController.add(true)
      ..calls.clear();

    trim.setEnd(25);

    expect(backend.calls, ['pause', 'seek 25000']);
  });

  test('leaving before the clip arrives opens nothing', () async {
    final source = Completer<ClipSource>();
    final trim = store(load: () => source.future);
    final loading = trim.load();

    await trim.dispose();
    source.complete(_source);
    await loading;

    expect(backend.opened, isEmpty);
    expect(trim.status, ClipTrimStatus.loading);
  });

  test('a clip already at the shortest length stays whole', () async {
    final trim = store(
      load: () async => const ClipSource(
        title: 'Short',
        url: 'https://d1ndex63qxojbr.cloudfront.net/r/a.mp4',
        length: 5,
      ),
    );
    await trim.load();
    backend.durationController.add(const Duration(milliseconds: 4995));
    trim
      ..setStart(3)
      ..setEnd(2);

    expect((trim.start, trim.end), (0.0, 5.0));
    await trim.publish();
    expect(published.single.duration, 5);
  });

  test('a failed publish never leaves the editor stuck', () async {
    final trim = ClipTrimStore(
      backend: backend,
      loadSource: () async => _source,
      publishCut: (_, _, _) async => throw StateError('offline'),
    );
    await trim.load();

    await trim.publish();

    expect(trim.status, ClipTrimStatus.ready);
    expect(trim.refusal, AccountEditOutcome.failed);
  });

  test('moving a handle shows its frame and stays inside the clip', () async {
    final trim = await loaded();
    backend.calls.clear();

    trim.setStart(10);
    expect(trim.start, 10);
    expect(backend.calls.last, 'seek 10000');

    trim.setStart(28);
    expect(trim.start, 25);

    trim.setStart(-3);
    expect(trim.start, 0);

    trim.setEnd(20);
    expect(trim.end, 20);
    expect(backend.calls.last, 'seek 20000');

    trim.setEnd(200);
    expect(trim.end, 30.016);

    trim.setEnd(1);
    expect(trim.end, 5);
    expect(trim.length, 5);
  });

  test('the whole selection slides without changing its length', () async {
    final trim = await loaded();
    trim.setEnd(10);
    backend.calls.clear();

    trim.shift(15);
    expect((trim.start, trim.end), (15.0, 25.0));
    expect(backend.calls.last, 'seek 15000');

    trim.shift(100);
    expect(trim.end, closeTo(30.016, 1e-9));
    expect(trim.length, closeTo(10, 1e-9));

    trim.shift(-500);
    expect((trim.start, trim.end), (0.0, 10.0));
  });

  test('a selection with no room to slide leaves the preview alone', () async {
    final trim = store();
    await trim.load();
    backend.durationController.add(const Duration(seconds: 30));
    backend.calls.clear();

    trim
      ..shift(3)
      ..shift(-3);

    expect((trim.start, trim.end), (0.0, 30.0));
    expect(backend.calls, isEmpty);
  });

  test('publishing sends the chosen moment and its title', () async {
    final trim = await loaded();
    trim
      ..setStart(2.5)
      ..setEnd(12.5)
      ..title = '  Clutch  ';

    await trim.publish();

    expect(published.single, (title: 'Clutch', offset: 2.5, duration: 10.0));
    expect(trim.status, ClipTrimStatus.published);
  });

  test('odd drag positions are sent to the millisecond', () async {
    final trim = await loaded();
    trim
      ..setStart(4 + 1 / 3)
      ..setEnd(14 + 1 / 3);

    await trim.publish();

    expect((published.single.offset, published.single.duration), (4.333, 10.0));
  });

  test('a refusal keeps the editor open and says why', () async {
    answer = const AccountEditResult(
      AccountEditOutcome.refused,
      code: 'not allowed',
    );
    final trim = await loaded();

    await trim.publish();

    expect(trim.status, ClipTrimStatus.ready);
    expect(trim.refusal, AccountEditOutcome.refused);
    expect(trim.refusalReason, 'not allowed');
  });

  test('no title, no publish', () async {
    final trim = await loaded();
    trim.title = '   ';

    expect(trim.canPublish, isFalse);
    await trim.publish();
    expect(published, isEmpty);
  });

  test('disposing releases the player', () async {
    final trim = await loaded();
    await trim.dispose();

    expect(backend.disposed, isTrue);
  });

  test('a live title too long for Twitch is shortened to fit', () async {
    final trim = store(
      load: () async => ClipSource(
        title: 'A' * 140,
        url: 'https://d1ndex63qxojbr.cloudfront.net/r/a.mp4',
        length: 20,
      ),
    );
    await trim.load();

    expect(trim.title.length, 100);
    expect(trim.canPublish, isTrue);
    trim.title = 'B' * 101;
    expect(trim.canPublish, isFalse);
  });

  test('a title with emoji is shortened without breaking one and fits '
      'Twitch\'s limit', () async {
    final trim = store(
      load: () async => ClipSource(
        title: '😀' * 120,
        url: 'https://d1ndex63qxojbr.cloudfront.net/r/a.mp4',
        length: 20,
      ),
    );
    await trim.load();

    expect(trim.title, '😀' * 50);
    expect(trim.canPublish, isTrue);
  });
}
