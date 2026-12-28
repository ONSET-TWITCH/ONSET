import 'package:flutter_test/flutter_test.dart';
import 'package:mobx/mobx.dart' show Observable, runInAction;
import 'package:mocktail/mocktail.dart';
import 'package:onset/models/stream.dart';
import 'package:onset/screens/channel/video/stores/ivs_video_store.dart';
import 'package:onset/screens/multistream/stores/multistream_store.dart';
import 'package:onset/services/playback_focus.dart';

class MockPlayer extends Mock implements IvsVideoStore {}

StreamTwitch stream(String id) =>
    StreamTwitch(id, 'login$id', 'Name$id', '1', 'Game', 'Title', 10, '', '');

void main() {
  late Map<String, MockPlayer> players;
  late PlaybackFocus focus;

  setUp(() {
    players = {};
    focus = PlaybackFocus();
  });

  MultistreamStore store() => MultistreamStore(
    focus: focus,
    createPlayer: (stream) {
      final player = MockPlayer();
      when(() => player.paused).thenReturn(false);
      when(player.handleAppBackground).thenAnswer((_) async {});
      players[stream.userId] = player;
      return player;
    },
  );

  test('the first stream is heard, the others are silent', () {
    final multi = store()
      ..add(stream('1'))
      ..add(stream('2'));

    expect(multi.tiles.map((t) => t.stream.userId), ['1', '2']);
    expect(multi.audible, 0);
    verify(() => players['1']!.setSilenced(false)).called(greaterThan(0));
    verify(() => players['2']!.setSilenced(true)).called(greaterThan(0));
  });

  test('tapping a stream gives it the sound', () {
    final multi = store()
      ..add(stream('1'))
      ..add(stream('2'));
    clearInteractions(players['1']);
    clearInteractions(players['2']);

    multi.listen(1);

    expect(multi.audible, 1);
    verify(() => players['1']!.setSilenced(true)).called(1);
    verify(() => players['2']!.setSilenced(false)).called(1);
  });

  test('Twitch credits two lives at a time: the one heard and the first of '
      'the others count', () {
    final counted = <String, bool>{};
    final live = Observable(<String>{'1', '2', '3', '4'});
    final multi = MultistreamStore(
      focus: focus,
      createPlayer: (stream) {
        final player = MockPlayer();
        when(() => player.paused).thenReturn(false);
        when(
          () => player.streamInfo,
        ).thenAnswer((_) => live.value.contains(stream.userId) ? stream : null);
        when(() => player.setCounted(any())).thenAnswer(
          (call) =>
              counted[stream.userId] = call.positionalArguments.single as bool,
        );
        return player;
      },
    );
    List<String> counting() => [
      for (final MapEntry(:key, :value) in counted.entries)
        if (value) key,
    ];

    for (final id in ['1', '2', '3', '4']) {
      multi.add(stream(id));
    }
    expect(counting(), ['1', '2']);

    runInAction(() => live.value = {'1', '3', '4'});
    expect(counting(), ['1', '3']);
    runInAction(() => live.value = {'1', '2', '3', '4'});
    expect(counting(), ['1', '2']);

    multi.listen(3);
    expect(counting(), ['1', '4']);

    multi.remove(0);
    counted.remove('1');
    expect(counting(), ['2', '4']);
  });

  test('four at most, never the same channel twice', () {
    final multi = store();
    for (final id in ['1', '2', '1', '3', '4', '5']) {
      multi.add(stream(id));
    }

    expect(multi.tiles.map((t) => t.stream.userId), ['1', '2', '3', '4']);
    expect(multi.isFull, isTrue);
    expect(multi.contains('1'), isTrue);
    expect(players.keys, ['1', '2', '3', '4']);
  });

  test('removing a stream releases its player and keeps the sound', () {
    final multi = store()
      ..add(stream('1'))
      ..add(stream('2'))
      ..add(stream('3'))
      ..listen(2);

    multi.remove(0);
    expect(multi.tiles.map((t) => t.stream.userId), ['2', '3']);
    expect(multi.audible, 1);
    verify(() => players['1']!.dispose()).called(1);

    clearInteractions(players['2']);
    multi.remove(1);
    expect(multi.audible, 0);
    verify(() => players['2']!.setSilenced(false)).called(1);
  });

  test('another player on top pauses every stream, then resumes them', () {
    final multi = store()
      ..add(stream('1'))
      ..add(stream('2'));
    final other = Object();
    focus
      ..register(other, onLost: () {}, onRegained: () {})
      ..claim(other);

    for (final player in players.values) {
      verify(() => player.setFocusSuppressed(true)).called(1);
      verify(player.handlePausePlay).called(1);
    }

    for (final player in players.values) {
      when(() => player.paused).thenReturn(true);
    }
    focus.release(other);
    for (final player in players.values) {
      verify(() => player.setFocusSuppressed(false)).called(1);
      verify(player.handlePausePlay).called(1);
    }
    multi.dispose();
  });

  test('back from the background, a covered grid stays paused', () {
    final multi = store()
      ..add(stream('1'))
      ..add(stream('2'));
    final other = Object();
    focus
      ..register(other, onLost: () {}, onRegained: () {})
      ..claim(other);
    for (final player in players.values) {
      when(() => player.paused).thenReturn(true);
      clearInteractions(player);
    }

    multi
      ..setBackground(true)
      ..setBackground(false);

    for (final player in players.values) {
      verifyNever(player.handlePausePlay);
      verifyNever(() => player.setFocusSuppressed(false));
    }
  });

  test('a silent stream is held in the background, even if it reloads', () {
    final multi = store()
      ..add(stream('1'))
      ..add(stream('2'));

    multi.setBackground(true);

    verify(() => players['2']!.setFocusSuppressed(true)).called(1);
    verifyNever(() => players['1']!.setFocusSuppressed(true));
  });

  test('leaving the app follows the player rules of the stream heard', () {
    final multi = store()
      ..add(stream('1'))
      ..add(stream('2'));

    multi.setBackground(true);
    verify(players['1']!.handleAppBackground).called(1);
    verifyNever(players['2']!.handleAppBackground);

    multi.setBackground(false);
    for (final player in players.values) {
      verify(player.handleAppResume).called(1);
    }
  });

  test('removing a stream keeps picture-in-picture for the others', () {
    final multi = store()
      ..add(stream('1'))
      ..add(stream('2'));

    multi.remove(1);

    verify(players['1']!.reassertAutoPip).called(1);
  });

  test('in the background only the stream that is heard keeps playing', () {
    final multi = store()
      ..add(stream('1'))
      ..add(stream('2'));

    multi.setBackground(true);
    verifyNever(players['1']!.handlePausePlay);
    verify(players['2']!.handlePausePlay).called(1);

    when(() => players['2']!.paused).thenReturn(true);
    multi.setBackground(false);
    verify(players['2']!.handlePausePlay).called(1);
  });

  test('leaving releases every player and the focus', () {
    final multi = store()
      ..add(stream('1'))
      ..add(stream('2'));
    var regained = false;
    final below = Object();
    focus
      ..register(below, onLost: () {}, onRegained: () => regained = true)
      ..claim(below)
      ..claim(multi);

    multi.dispose();

    for (final player in players.values) {
      verify(player.dispose).called(1);
    }
    expect(regained, isTrue);
  });
}
