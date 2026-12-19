import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/models/channel_profile.dart';
import 'package:onset/screens/channel/video/player_glyph.dart';
import 'package:onset/screens/channel_profile/widgets/profile_header.dart';
import 'package:onset/screens/channel_profile/widgets/profile_live_card.dart';
import 'package:onset/screens/home/stream_list/stream_card_parts.dart';
import 'package:onset/screens/home/stream_list/streams_list.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/screens/settings/widgets/settings_kit.dart';
import 'package:onset/screens/vod/widgets/vod_info_strip.dart';
import 'package:onset/theme.dart';
import 'package:onset/widgets/new_feature_pill.dart';
import 'package:onset/widgets/sheet/onset_sheet.dart';

import '../helpers/l10n.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

const _selected = {WidgetState.selected};

ChannelProfile _liveProfile() => ChannelProfile(
  id: '42',
  login: 'streamer',
  displayName: 'Streamer',
  live: LiveStatus(isRerun: false, viewers: 100, startedAt: DateTime.now()),
);

void _expectControlsFollow(ThemeData theme, Color live) {
  expect(theme.filledButtonTheme.style!.backgroundColor!.resolve({}), live);
  expect(
    theme.segmentedButtonTheme.style!.backgroundColor!.resolve(_selected),
    live,
  );
  expect(theme.switchTheme.trackColor!.resolve(_selected), live);
  expect(theme.checkboxTheme.fillColor!.resolve(_selected), live);
  expect(theme.radioTheme.fillColor!.resolve(_selected), live);
  expect(theme.progressIndicatorTheme.color, live);
  expect(
    WidgetStateProperty.resolveAs<BorderSide?>(
      theme.chipTheme.side,
      _selected,
    )!.color,
    live,
  );
  expect(theme.tabBarTheme.indicatorColor, live);
}

void main() {
  const lime = Color(0xffc8ff3d);

  group('the default accent', () {
    test('is the signal lime', () {
      expect(Color(SettingsStore().accentColor), OnsetTokens.accent);
    });

    test('tints the current drawer row like the old lime tint', () {
      expect(
        OnsetColors.dark.accent.withValues(alpha: 0.1).toARGB32(),
        0x1AC8FF3D,
      );
    });

    test('keeps the ONSET palette in both themes', () {
      const themes = OnsetThemes(colorSchemeSeed: lime);

      expect(
        identical(themes.light.extension<OnsetColors>(), OnsetColors.light),
        isTrue,
      );
      expect(
        identical(themes.dark.extension<OnsetColors>(), OnsetColors.dark),
        isTrue,
      );
      _expectControlsFollow(themes.light, const Color(0xFF6B9E00));
      _expectControlsFollow(themes.dark, OnsetTokens.accent);
      expect(OnsetColors.light.accent, OnsetTokens.accent);
      expect(OnsetColors.dark.accent, OnsetTokens.accent);
      expect(themes.light.colorScheme, ColorScheme.fromSeed(seedColor: lime));
      expect(
        themes.dark.colorScheme,
        ColorScheme.fromSeed(seedColor: lime, brightness: Brightness.dark),
      );
    });
  });

  group('a chosen accent', () {
    const seeds = [
      Colors.blue,
      Colors.red,
      Colors.purple,
      Colors.teal,
      Colors.orange,
      Colors.pink,
      Colors.yellow,
    ];

    for (final seed in seeds) {
      group(seed.toARGB32().toRadixString(16), () {
        final themes = OnsetThemes(colorSchemeSeed: seed);

        for (final theme in [themes.light, themes.dark]) {
          final name = theme.brightness.name;
          final colors = theme.extension<OnsetColors>()!;

          test('$name: the controls take it', () {
            expect(colors.live, theme.colorScheme.primary);
            expect(colors.live, isNot(OnsetColors.light.live));
            expect(colors.live, isNot(OnsetColors.dark.live));
            _expectControlsFollow(theme, colors.live);
          });

          test('$name: what sits on it stays readable', () {
            final style = theme.filledButtonTheme.style!;
            expect(
              _contrast(
                style.foregroundColor!.resolve({})!,
                style.backgroundColor!.resolve({})!,
              ),
              greaterThanOrEqualTo(4.5),
            );
            expect(
              _contrast(
                theme.switchTheme.thumbColor!.resolve(_selected)!,
                theme.switchTheme.trackColor!.resolve(_selected)!,
              ),
              greaterThanOrEqualTo(4.5),
            );
            expect(
              _contrast(
                theme.checkboxTheme.checkColor!.resolve(_selected)!,
                theme.checkboxTheme.fillColor!.resolve(_selected)!,
              ),
              greaterThanOrEqualTo(4.5),
            );
          });

          test('$name: sub notices take it and stay readable', () {
            expect(colors.subNoticeAccent, colors.live);
            expect(colors.subNoticeText, colors.live);
            expect(
              colors.subNoticeBackground,
              isNot(OnsetColors.light.subNoticeBackground),
            );
            expect(
              colors.subNoticeBackground,
              isNot(OnsetColors.dark.subNoticeBackground),
            );
            expect(
              _contrast(colors.subNoticeText, colors.subNoticeBackground),
              greaterThanOrEqualTo(4.5),
            );
            expect(
              _contrast(colors.subNoticeAccent, colors.subNoticeBackground),
              greaterThanOrEqualTo(3),
            );
          });

          test("$name: the bright accent is the dark theme's live", () {
            final dark = themes.dark.extension<OnsetColors>()!;
            expect(colors.accent, dark.live);
            expect(
              _contrast(colors.accent, OnsetTokens.backgroundDark),
              greaterThanOrEqualTo(4.5),
            );
          });
        }
      });
    }
  });

  group('a vivid pick stays close in hue', () {
    const seeds = [
      Color(0xFFC9FF3D),
      Color(0xFFFFEB3B),
      Color(0xFFFF1744),
      Color(0xFF2979FF),
    ];

    for (final seed in seeds) {
      test(seed.toARGB32().toRadixString(16), () {
        final accent = OnsetThemes(
          colorSchemeSeed: seed,
        ).dark.extension<OnsetColors>()!.accent;
        final diff =
            (HSVColor.fromColor(seed).hue - HSVColor.fromColor(accent).hue)
                .abs();
        expect(diff < 180 ? diff : 360 - diff, lessThan(15));
      });
    }
  });

  group('what is drawn on live', () {
    const seeds = [
      OnsetTokens.accent,
      Color(0xFF2196F3),
      Color(0xFFF44336),
      Color(0xFF9C27B0),
    ];

    for (final seed in seeds) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets('${seed.toARGB32().toRadixString(16)} ${mode.name}: '
            'the LIVE badge and the switch knob', (tester) async {
          await pumpLocalized(
            tester,
            const Column(children: [LiveBadge(), SettingsSwitch(value: true)]),
            locale: en,
            themeMode: mode,
            seed: seed,
          );
          final live = Theme.of(
            tester.element(find.byType(LiveBadge)),
          ).extension<OnsetColors>()!.live;
          final text = tester
              .widget<Text>(
                find.descendant(
                  of: find.byType(LiveBadge),
                  matching: find.byType(Text),
                ),
              )
              .style!
              .color!;
          final knob =
              (tester
                          .widget<AnimatedContainer>(
                            find
                                .descendant(
                                  of: find.byType(SettingsSwitch),
                                  matching: find.byType(AnimatedContainer),
                                )
                                .last,
                          )
                          .decoration!
                      as BoxDecoration)
                  .color!;

          for (final foreground in [text, knob]) {
            if (seed == OnsetTokens.accent) {
              expect(foreground, OnsetTokens.backgroundDark);
            } else {
              expect(_contrast(foreground, live), greaterThanOrEqualTo(4.5));
            }
          }
        });

        testWidgets('${seed.toARGB32().toRadixString(16)} ${mode.name}: '
            'the other signal pills', (tester) async {
          await pumpLocalized(
            tester,
            Material(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const NewFeaturePill(),
                    const NewVideosBadge(count: 3),
                    const RecordingBadge(),
                    ProfileActions(
                      login: 'streamer',
                      name: 'Streamer',
                      live: true,
                      onOpenChannel: () {},
                      large: true,
                    ),
                    ProfileLiveCard(profile: _liveProfile(), onOpen: () {}),
                  ],
                ),
              ),
            ),
            locale: en,
            themeMode: mode,
            seed: seed,
          );
          final live = Theme.of(
            tester.element(find.byType(NewFeaturePill)),
          ).extension<OnsetColors>()!.live;
          Color text(Finder finder) => tester
              .widget<Text>(
                find.descendant(of: finder, matching: find.byType(Text)),
              )
              .style!
              .color!;
          final dot =
              (tester
                          .widget<Container>(
                            find
                                .descendant(
                                  of: find.byType(RecordingBadge),
                                  matching: find.byType(Container),
                                )
                                .at(1),
                          )
                          .decoration!
                      as BoxDecoration)
                  .color!;
          final play = tester
              .widget<PlayerGlyph>(
                find.descendant(
                  of: find.byType(ProfileActions),
                  matching: find.byType(PlayerGlyph),
                ),
              )
              .color;
          final badge = tester
              .widget<Text>(
                find.descendant(
                  of: find.byType(ProfileLiveCard),
                  matching: find.text('LIVE'),
                ),
              )
              .style!
              .color!;

          for (final foreground in [
            text(find.byType(NewFeaturePill)),
            text(find.byType(NewVideosBadge)),
            text(find.byType(RecordingBadge)),
            dot,
            play,
            badge,
          ]) {
            if (seed == OnsetTokens.accent) {
              expect(foreground, OnsetTokens.backgroundDark);
            } else {
              expect(_contrast(foreground, live), greaterThanOrEqualTo(4.5));
            }
          }
        });
      }
    }
  });

  group('text on a primary button', () {
    List<Color> foregrounds(ThemeData theme) => [
      theme.filledButtonTheme.style!.foregroundColor!.resolve({})!,
      theme.segmentedButtonTheme.style!.foregroundColor!.resolve(_selected)!,
      theme.checkboxTheme.checkColor!.resolve(_selected)!,
      theme.switchTheme.thumbColor!.resolve(_selected)!,
    ];

    test('is dark on the light theme\'s default green', () {
      final theme = const OnsetThemes(colorSchemeSeed: lime).light;
      for (final foreground in foregrounds(theme)) {
        expect(foreground, OnsetTokens.backgroundDark);
        expect(
          _contrast(foreground, const Color(0xFF6B9E00)),
          greaterThanOrEqualTo(4.5),
        );
      }
    });

    test('stays dark on the dark theme\'s lime', () {
      final theme = const OnsetThemes(colorSchemeSeed: lime).dark;
      for (final foreground in foregrounds(theme)) {
        expect(foreground, OnsetTokens.backgroundDark);
      }
    });

    test('is white on a dark chosen accent', () {
      final theme = const OnsetThemes(colorSchemeSeed: Colors.indigo).light;
      expect(
        theme.extension<OnsetColors>()!.live.computeLuminance(),
        lessThan(0.18),
      );
      for (final foreground in foregrounds(theme)) {
        expect(foreground, Colors.white);
      }
    });

    for (final (seed, expected) in [
      (lime, OnsetTokens.backgroundDark),
      (Colors.indigo, Colors.white),
    ]) {
      testWidgets('sheets follow it, ${seed.toARGB32().toRadixString(16)}', (
        tester,
      ) async {
        await pumpLocalized(
          tester,
          const SizedBox(),
          locale: en,
          themeMode: ThemeMode.light,
          seed: seed,
        );
        final context = tester.element(find.byType(SizedBox));
        expect(SheetColors.onAccentOf(context), expected);
        expect(SettingsColors.onAccentOf(context), expected);
      });
    }
  });

  test('copyWith and lerp carry the bright accent', () {
    expect(OnsetColors.dark.copyWith(accent: Colors.blue).accent, Colors.blue);
    expect(OnsetColors.dark.copyWith(live: Colors.red).accent, lime);
    expect(
      OnsetColors.light
          .copyWith(accent: Colors.blue)
          .lerp(OnsetColors.dark, 0.5)
          .accent,
      Color.lerp(Colors.blue, lime, 0.5),
    );
  });
}
