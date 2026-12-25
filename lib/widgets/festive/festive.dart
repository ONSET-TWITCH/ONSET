import 'package:flutter/widgets.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/widgets/motion/reduce_motion.dart';
import 'package:provider/provider.dart';

enum FestiveSeason { christmas, newYear }

abstract final class Festive {
  static DateTime Function() clock = DateTime.now;

  static const newYear = 2027;
  static DateTime get midnight => DateTime(newYear);
  static DateTime get over => DateTime(newYear, 1, 4);

  static FestiveSeason? seasonAt(DateTime now) {
    if (now.month == 12) return FestiveSeason.christmas;
    if (now.isBefore(midnight) || !now.isBefore(over)) return null;
    return FestiveSeason.newYear;
  }

  static bool allowedIn(BuildContext context) =>
      (context.read<SettingsStore?>()?.festiveEffects ?? false) &&
      !reduceMotionOf(context);

  static FestiveSeason? seasonIn(BuildContext context) =>
      allowedIn(context) ? seasonAt(clock()) : null;
}

class FestiveScope extends InheritedWidget {
  const FestiveScope({super.key, required this.season, required super.child});

  final FestiveSeason? season;

  static FestiveSeason? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FestiveScope>()?.season;

  @override
  bool updateShouldNotify(FestiveScope old) => old.season != season;
}
