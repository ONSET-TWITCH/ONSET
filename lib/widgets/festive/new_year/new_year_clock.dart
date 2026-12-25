import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:onset/widgets/festive/festive.dart';

class NewYearClock extends ChangeNotifier {
  static final shared = NewYearClock();

  static const count = 6.0;
  static const moment = 4.2;
  static const smallest = 300.0;
  static const _longest = Duration(hours: 1);

  Timer? _timer;
  AppLifecycleListener? _lifecycle;
  bool _away = false;
  bool _near = false;
  bool? _home;
  FestiveSeason? _season;

  static double get now =>
      Festive.clock().difference(Festive.midnight).inMicroseconds / 1e6;

  bool get near => _near;
  bool get away => _away;
  bool? get homeInFront => _home;

  set homeInFront(bool? value) {
    if (value == _home) return;
    _home = value;
    notifyListeners();
  }

  void start() {
    _lifecycle ??= AppLifecycleListener(
      onHide: () => _leave(true),
      onShow: () => _leave(false),
      onResume: () => _leave(false),
    );
    sync();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    _lifecycle?.dispose();
    _lifecycle = null;
    _away = _near = false;
  }

  void _leave(bool away) {
    if (away == _away) return;
    _away = away;
    sync();
    notifyListeners();
  }

  void sync() {
    _timer?.cancel();
    _timer = null;
    final at = now;
    final near = !_away && at >= -count && at < moment;
    final season = Festive.seasonAt(Festive.clock());
    if (!_away) _schedule(at);
    if (near == _near && season == _season) return;
    _near = near;
    _season = season;
    notifyListeners();
  }

  void _schedule(double at) {
    final over = Festive.over.difference(Festive.midnight).inSeconds;
    for (final next in [-count, 0.0, moment, over]) {
      if (next <= at) continue;
      final wait = Duration(microseconds: ((next - at) * 1e6).ceil());
      _timer = Timer(wait > _longest ? _longest : wait, sync);
      return;
    }
  }
}
