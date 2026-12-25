import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:mobx/mobx.dart';
import 'package:onset/apis/twitch_account_gql_service.dart';
import 'package:onset/models/clip.dart';
import 'package:onset/models/profile_edit.dart';
import 'package:onset/screens/clips/clip_media_backend.dart';

part 'clip_trim_store.g.dart';

enum ClipTrimStatus { loading, unavailable, ready, publishing, published }

class ClipTrimStore = ClipTrimStoreBase with _$ClipTrimStore;

abstract class ClipTrimStoreBase with Store {
  ClipTrimStoreBase({
    required this.backend,
    required this.loadSource,
    required this.publishCut,
  });

  final ClipMediaBackend backend;
  final Future<ClipSource> Function() loadSource;
  final Future<AccountEditResult<String>> Function(
    String title,
    double offset,
    double duration,
  )
  publishCut;

  static const _minLength = TwitchAccountGqlService.minClipSeconds;
  static const _maxLength = TwitchAccountGqlService.maxClipSeconds;

  final _subscriptions = <StreamSubscription<Object>>[];
  var _disposed = false;
  var _looping = false;

  @readonly
  ClipTrimStatus _status = ClipTrimStatus.loading;

  @readonly
  double _start = 0;

  @readonly
  double _end = 0;

  @readonly
  double _clipLength = 0;

  @readonly
  double _position = 0;

  @readonly
  bool _playing = false;

  @readonly
  AccountEditOutcome? _refusal;

  @readonly
  String? _refusalReason;

  @observable
  String title = '';

  @computed
  double get length => _end - _start;

  @computed
  bool get canPublish {
    final text = title.trim();
    return _status == ClipTrimStatus.ready &&
        text.isNotEmpty &&
        text.length <= TwitchAccountGqlService.maxClipTitleLength;
  }

  @action
  Future<void> load() async {
    final ClipSource source;
    try {
      source = await loadSource();
    } catch (_) {
      if (!_disposed) {
        runInAction(() => _status = ClipTrimStatus.unavailable);
      }
      return;
    }
    if (_disposed) return;
    runInAction(() {
      title = _fit(source.title.trim());
      _end = _clamp(source.length, _minLength, _maxLength);
      _clipLength = _end;
      _position = _start;
      _status = ClipTrimStatus.ready;
    });
    _subscriptions
      ..add(backend.duration.listen(_onDuration))
      ..add(backend.position.listen(_onPosition))
      ..add(backend.playing.listen((on) => runInAction(() => _playing = on)))
      ..add(backend.completed.listen(_onCompleted));
    await backend.open(source.url);
  }

  @action
  void _onDuration(Duration duration) {
    final seconds = duration.inMilliseconds / 1000;
    if (seconds <= 0) return;
    _clipLength = math.max(seconds, _minLength);
    _end = math.min(_end, _clipLength);
    _start = math.min(_start, _end - _minLength);
  }

  @action
  void _onPosition(Duration position) {
    _position = position.inMilliseconds / 1000;
    if (_position < _end) {
      _looping = false;
    } else if (_playing && !_looping) {
      _looping = true;
      unawaited(backend.seek(_seconds(_start)));
    }
  }

  Future<void> _onCompleted(bool completed) async {
    if (!completed || _disposed) return;
    await backend.seek(_seconds(_start));
    if (!_disposed) await backend.play();
  }

  ({double min, double max}) get startRange =>
      (min: math.max(0, _end - _maxLength), max: _end - _minLength);

  ({double min, double max}) get endRange => (
    min: _start + _minLength,
    max: math.min(_clipLength, _start + _maxLength),
  );

  @action
  void setStart(double seconds) {
    _start = _clamp(seconds, startRange.min, startRange.max);
    _showFrame(_start);
  }

  @action
  void setEnd(double seconds) {
    _end = _clamp(seconds, endRange.min, endRange.max);
    _showFrame(_end);
  }

  @action
  void shift(double seconds) {
    final length = this.length;
    final to = _clamp(_start + seconds, 0, _clipLength - length);
    if (to == _start) return;
    _start = to;
    _end = to + length;
    unawaited(backend.seek(_seconds(_start)));
  }

  void _showFrame(double seconds) {
    if (_playing) unawaited(backend.pause());
    _position = seconds;
    unawaited(backend.seek(_seconds(seconds)));
  }

  Future<void> togglePlay() async {
    if (_playing) return backend.pause();
    if (_position >= _end - 0.1) await backend.seek(_seconds(_start));
    if (!_disposed) await backend.play();
  }

  @action
  Future<void> publish() async {
    if (!canPublish) return;
    _status = ClipTrimStatus.publishing;
    _refusal = null;
    _refusalReason = null;
    AccountEditResult<String> result;
    try {
      result = await publishCut(title.trim(), _ms(_start), _ms(length));
    } catch (_) {
      result = const AccountEditResult.failed();
    }
    runInAction(() {
      if (result.succeeded) {
        _status = ClipTrimStatus.published;
      } else {
        _refusal = result.outcome;
        _refusalReason = result.code;
        _status = ClipTrimStatus.ready;
      }
    });
  }

  Future<void> dispose() async {
    _disposed = true;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    await backend.dispose();
  }

  static String _fit(String text) {
    var kept = text.characters;
    while (kept.string.length > TwitchAccountGqlService.maxClipTitleLength) {
      kept = kept.skipLast(1);
    }
    return kept.string.trimRight();
  }

  static double _clamp(num value, num lower, num upper) =>
      lower > upper ? upper.toDouble() : value.clamp(lower, upper).toDouble();

  static double _ms(double seconds) => (seconds * 1000).round() / 1000;

  static Duration _seconds(double seconds) =>
      Duration(milliseconds: (seconds * 1000).round());
}
