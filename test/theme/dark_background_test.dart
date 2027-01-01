import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/screens/home/stream_list/stream_card_parts.dart';
import 'package:onset/screens/settings/widgets/settings_kit.dart';
import 'package:onset/screens/whispers/whisper_kit.dart';
import 'package:onset/theme.dart';
import 'package:onset/widgets/sheet/onset_sheet.dart';

double _contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

void main() {
  test('the standard background changes no colour', () {
    for (final token in const [
      OnsetTokens.surfaceDark,
      OnsetTokens.raisedDark,
      Color(0xFF0E0E0E),
    ]) {
      expect(onDarkGround(token, OnsetTokens.backgroundDark), token);
    }
    final themes = OnsetThemes(colorSchemeSeed: OnsetTokens.accent);
    expect(themes.dark.scaffoldBackgroundColor, OnsetTokens.backgroundDark);
    expect(themes.dark.cardTheme.color, OnsetTokens.surfaceDark);
  });

  test('any picked colour is darkened until text reads on it', () {
    for (final picked in [
      Colors.white,
      Colors.blue,
      Colors.yellow,
      const Color(0xFF00FF00),
      const Color(0xFF9146FF),
      Colors.black,
    ]) {
      final ground = readableDarkGround(picked);
      final raised = onDarkGround(OnsetTokens.raisedDark, ground);
      expect(_contrast(OnsetTokens.textPrimaryDark, raised), greaterThan(9));
      expect(
        _contrast(OnsetTokens.textSecondaryDark, raised),
        greaterThan(4.5),
      );
    }
    expect(readableDarkGround(Colors.black), Colors.black);
  });

  testWidgets('pure black reaches the pages, cards and sheets', (tester) async {
    late BuildContext context;
    Future<void> pump(Color ground, {Brightness brightness = Brightness.dark}) {
      final themes = OnsetThemes(
        colorSchemeSeed: OnsetTokens.accent,
        darkBackground: ground,
      );
      return tester.pumpWidget(
        Theme(
          data: brightness == Brightness.dark ? themes.dark : themes.light,
          child: Builder(
            builder: (inner) {
              context = inner;
              return const SizedBox();
            },
          ),
        ),
      );
    }

    await pump(OnsetTokens.backgroundDark);
    expect(FeedColors.of(context), same(FeedColors.dark));
    expect(SettingsColors.of(context), same(SettingsColors.dark));

    await pump(Colors.black);
    expect(Theme.of(context).scaffoldBackgroundColor, Colors.black);
    for (final (color, token) in [
      (FeedColors.of(context).surface, FeedColors.dark.surface),
      (SettingsColors.of(context).card, SettingsColors.dark.card),
      (WhisperColors.of(context).card, WhisperColors.dark.card),
      (SheetColors.of(context).sheet, SheetColors.dark.sheet),
    ]) {
      expect(color.computeLuminance(), lessThan(token.computeLuminance()));
      expect(color, isNot(Colors.black));
    }

    await pump(Colors.black, brightness: Brightness.light);
    expect(
      Theme.of(context).scaffoldBackgroundColor,
      OnsetTokens.backgroundLight,
    );
    expect(FeedColors.of(context), same(FeedColors.light));
  });
}
