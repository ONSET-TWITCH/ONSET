import 'dart:async';

import 'package:mobx/mobx.dart';
import 'package:onset/models/stream.dart';
import 'package:onset/screens/channel/video/stores/ivs_video_store.dart';
import 'package:onset/services/playback_focus.dart';

part 'multistream_store.g.dart';

class MultistreamTile {
  const MultistreamTile({required this.stream, required this.player});

  final StreamTwitch stream;
  final IvsVideoStore player;
}

class MultistreamStore = MultistreamStoreBase with _$MultistreamStore;

abstract class MultistreamStoreBase with Store {
  MultistreamStoreBase({required this.createPlayer, PlaybackFocus? focus})
    : _focus = focus ?? PlaybackFocus.shared {
    _focus
      ..register(this, onLost: _pauseAll, onRegained: _resumeAll)
      ..claim(this);
    _disposeCounting = autorun((_) => _countTwo());
  }

  static const maxTiles = 4;

  final IvsVideoStore Function(StreamTwitch stream) createPlayer;
  final PlaybackFocus _focus;

  final tiles = ObservableList<MultistreamTile>();

  @readonly
  int _audible = 0;

  late final ReactionDisposer _disposeCounting;
  final _resume = <IvsVideoStore>{};
  var _background = false;
  var _focusLost = false;

  @computed
  bool get isFull => tiles.length >= maxTiles;

  bool contains(String userId) =>
      tiles.any((tile) => tile.stream.userId == userId);

  @action
  void add(StreamTwitch stream) {
    if (isFull || contains(stream.userId)) return;
    tiles.add(MultistreamTile(stream: stream, player: createPlayer(stream)));
    _applySound();
  }

  @action
  void remove(int index) {
    if (index < 0 || index >= tiles.length) return;
    final removed = tiles.removeAt(index).player;
    _resume.remove(removed);
    _held.remove(removed);
    removed.dispose();
    if (index < _audible || _audible >= tiles.length) {
      _audible = index < _audible ? _audible - 1 : 0;
    }
    _applySound();
    for (final tile in tiles) {
      tile.player.reassertAutoPip();
    }
  }

  @action
  void listen(int index) {
    if (index < 0 || index >= tiles.length || index == _audible) return;
    _audible = index;
    _applySound();
  }

  void _applySound() {
    for (final (index, tile) in tiles.indexed) {
      tile.player.setSilenced(index != _audible);
    }
    _applyHolds();
  }

  void _countTwo() {
    final heard = tiles.elementAtOrNull(_audible)?.player;
    final others = [
      for (final tile in tiles)
        if (tile.player != heard) tile.player,
    ];
    final second =
        others.where((player) => player.streamInfo != null).firstOrNull ??
        others.firstOrNull;
    for (final MultistreamTile(:player) in tiles) {
      player.setCounted(player == heard || player == second);
    }
  }

  void setBackground(bool background) {
    _background = background;
    _applyHolds();
    if (background) {
      if (tiles.elementAtOrNull(_audible) case final tile?) {
        unawaited(tile.player.handleAppBackground());
      }
    } else {
      for (final tile in tiles) {
        tile.player.handleAppResume();
      }
    }
  }

  void _pauseAll() {
    _focusLost = true;
    _applyHolds();
  }

  void _resumeAll() {
    _focusLost = false;
    _applyHolds();
  }

  final _held = <IvsVideoStore>{};

  void _applyHolds() {
    for (final (index, tile) in tiles.indexed) {
      final player = tile.player;
      final hold = _focusLost || (_background && index != _audible);
      if (hold == _held.contains(player)) continue;
      player.setFocusSuppressed(hold);
      if (hold) {
        _held.add(player);
        if (!player.paused) {
          _resume.add(player);
          player.handlePausePlay();
        }
      } else {
        _held.remove(player);
        if (_resume.remove(player) && player.paused) player.handlePausePlay();
      }
    }
  }

  void dispose() {
    _disposeCounting();
    for (final tile in tiles) {
      tile.player.dispose();
    }
    _focus.release(this);
  }
}
