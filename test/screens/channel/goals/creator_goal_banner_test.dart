import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobx/mobx.dart';
import 'package:onset/l10n/app_localizations.dart';
import 'package:onset/models/creator_goal.dart';
import 'package:onset/screens/channel/goals/creator_goal_banner.dart';
import 'package:onset/widgets/motion/rolling_number.dart';
import 'package:onset/widgets/sheet/onset_sheet.dart';
import 'package:onset/widgets/sheet/sheet_glyph.dart';

import '../../../helpers/l10n.dart';

CreatorGoal _goal({
  String id = 'g',
  CreatorGoalKind kind = CreatorGoalKind.subs,
  CreatorGoalState state = CreatorGoalState.active,
  int current = 3,
  int target = 10,
  String description = 'New camera',
}) => CreatorGoal(
  id: id,
  kind: kind,
  state: state,
  description: description,
  current: current,
  target: target,
);

Finder _progress(String text) =>
    find.byWidgetPredicate((w) => w is RollingNumber && w.text == text);

void main() {
  testWidgets('shows nothing without a goal', (tester) async {
    await pumpLocalized(
      tester,
      Scaffold(body: CreatorGoalBanner(goals: () => const [])),
      locale: en,
    );
    expect(find.byType(CreatorGoalRow), findsNothing);
  });

  testWidgets('shows a single goal without a number', (tester) async {
    await pumpLocalized(
      tester,
      Scaffold(body: CreatorGoalBanner(goals: () => [_goal()])),
      locale: en,
    );
    expect(find.text('Goal'), findsNothing);
    expect(find.text('New camera'), findsOneWidget);
    expect(_progress('3 of 10'), findsOneWidget);
    expect(find.text('1/1'), findsNothing);
  });

  testWidgets('a goal pin is one line over its bar', (tester) async {
    await pumpLocalized(
      tester,
      Scaffold(
        body: CreatorGoalBanner(
          goals: () => [
            _goal(
              id: 'a',
              description: 'A brand new camera',
            ),
            _goal(id: 'b', kind: CreatorGoalKind.followers),
          ],
          onDismiss: (_) {},
        ),
      ),
      locale: en,
    );
    final pin = find.byType(CreatorGoalRow).first;
    final name = find.descendant(
      of: pin,
      matching: find.textContaining('A brand new camera'),
    );
    final row = tester.getCenter(name).dy;
    expect(find.descendant(of: pin, matching: find.text('1/2')), findsNothing);
    for (final part in [
      find.descendant(of: pin, matching: _progress('3 of 10')),
      find.descendant(
        of: pin,
        matching: find.byWidgetPredicate(
          (w) => w is SheetGlyph && w.kind == SheetGlyphKind.close,
        ),
      ),
    ]) {
      expect(tester.getCenter(part).dy, moreOrLessEquals(row, epsilon: 1));
    }
    expect(tester.widget<Text>(name).maxLines, 2);
    expect(
      tester
          .getTopLeft(
            find.descendant(
              of: pin,
              matching: find.byType(LinearProgressIndicator),
            ),
          )
          .dy,
      greaterThan(tester.getBottomLeft(name).dy),
    );
    for (final goal in tester.widgetList(find.byType(CreatorGoalRow))) {
      expect(tester.getSize(find.byWidget(goal)).height, lessThanOrEqualTo(64));
    }
  });

  test('a Bits goal is named like the other kinds', () {
    expect(
      creatorGoalTitle(lookupAppLocalizations(en), CreatorGoalKind.bits),
      'Bits goal',
    );
    expect(
      creatorGoalTitle(lookupAppLocalizations(fr), CreatorGoalKind.bits),
      'Objectif de Bits',
    );
  });

  for (final (locale, word, kindName) in [
    (en, 'goal', 'Follower goal'),
    (fr, 'objectif', 'Objectif de followers'),
  ]) {
    testWidgets('a goal without a description says "$word" once, '
        '${locale.languageCode}', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpLocalized(
        tester,
        Scaffold(
          body: CreatorGoalBanner(
            goals: () => [
              _goal(kind: CreatorGoalKind.followers, description: ''),
            ],
          ),
        ),
        locale: locale,
      );
      final saying = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
          .where((text) => text.toLowerCase().contains(word));
      expect(saying, [kindName]);
      expect(
        find.bySemanticsLabel(RegExp('^$kindName, [^,]+\$')),
        findsOneWidget,
      );
      semantics.dispose();
    });
  }

  testWidgets('a reached goal marks itself in the deep accent on light', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      Scaffold(
        body: CreatorGoalBanner(
          goals: () => [_goal(state: CreatorGoalState.reached)],
        ),
      ),
      locale: en,
      themeMode: ThemeMode.light,
    );
    await tester.pumpAndSettle();
    const live = Color(0xFF6B9E00);
    expect(
      tester
          .widget<SheetGlyph>(
            find.byWidgetPredicate(
              (w) => w is SheetGlyph && w.kind == SheetGlyphKind.check,
            ),
          )
          .color,
      live,
    );
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .color,
      live,
    );
  });

  testWidgets('a reached goal says so in place of its numbers', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpLocalized(
      tester,
      Scaffold(
        body: CreatorGoalBanner(
          goals: () => [
            _goal(
              kind: CreatorGoalKind.newSubPoints,
              state: CreatorGoalState.reached,
              current: 250,
              target: 250,
              description: '',
            ),
          ],
        ),
      ),
      size: const Size(400, 844),
    );
    await tester.pumpAndSettle();
    final live = tester
        .widget<SheetGlyph>(
          find.byWidgetPredicate(
            (w) => w is SheetGlyph && w.kind == SheetGlyphKind.check,
          ),
        )
        .color;
    final name = find.text('Objectif de nouveaux points d’abonnement');
    expect(name, findsOneWidget);
    expect(find.textContaining('Objectif atteint ·'), findsNothing);
    expect(_progress('250 sur 250'), findsNothing);
    final reached = tester.widget<Text>(find.text('Objectif atteint'));
    expect(
      reached.style?.color,
      SheetColors.of(tester.element(find.text('Objectif atteint'))).text,
    );
    expect(reached.style?.fontWeight, FontWeight.w600);
    expect(
      reached.style?.fontFeatures,
      contains(const FontFeature.tabularFigures()),
    );
    expect(
      tester.getCenter(find.text('Objectif atteint')).dy,
      moreOrLessEquals(tester.getCenter(name).dy, epsilon: 1),
    );
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .color,
      live,
    );
    expect(
      find.bySemanticsLabel(
        'Objectif atteint, Objectif de nouveaux points d’abonnement, '
        '250 sur 250',
      ),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('numbers goals for screen readers only when several run at '
      'once', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpLocalized(
      tester,
      Scaffold(
        body: CreatorGoalBanner(
          goals: () => [
            _goal(id: 'a'),
            _goal(id: 'b', kind: CreatorGoalKind.followers),
          ],
        ),
      ),
      locale: en,
    );
    expect(find.text('1/2'), findsNothing);
    expect(find.text('2/2'), findsNothing);
    expect(find.bySemanticsLabel(RegExp('^1/2, ')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^2/2, ')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a long goal text gets two lines before it is cut', (
    tester,
  ) async {
    const text =
        'A brand new camera, a better microphone, more light and a desk '
        'that does not wobble every time the chat gets loud';
    await pumpLocalized(
      tester,
      Scaffold(
        body: CreatorGoalBanner(goals: () => [_goal(description: text)]),
      ),
      locale: en,
      size: const Size(400, 844),
    );
    final name = find.text(text);
    expect(tester.widget<Text>(name).maxLines, 2);
    expect(tester.getSize(name).height, greaterThan(30));
    expect(tester.takeException(), isNull);
  });

  testWidgets('follows the store and opens the details', (tester) async {
    final goals = Observable<List<CreatorGoal>>(const []);
    await pumpLocalized(
      tester,
      Scaffold(body: CreatorGoalBanner(goals: () => goals.value)),
      locale: en,
    );
    runInAction(() => goals.value = [_goal(current: 10)]);
    await tester.pumpAndSettle();
    expect(find.text('Goal reached'), findsOneWidget);
    expect(find.text('New camera'), findsOneWidget);
    expect(tester.getSize(find.byType(CreatorGoalRow)).height, lessThan(64));

    await tester.tap(find.byType(CreatorGoalRow));
    await tester.pumpAndSettle();
    expect(find.byType(CreatorGoalDialog), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(CreatorGoalDialog),
        matching: find.text('New camera'),
      ),
      findsOneWidget,
    );
    expect(
      find.text(
        'The channel reached this goal. Thanks to everyone who chipped in!',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(CreatorGoalDialog), findsNothing);
  });

  testWidgets('the close button hides the goal it sits on', (tester) async {
    final dismissed = <String>[];
    final semantics = tester.ensureSemantics();
    await pumpLocalized(
      tester,
      Scaffold(
        body: CreatorGoalBanner(
          goals: () => [_goal(id: 'a'), _goal(id: 'b')],
          onDismiss: dismissed.add,
        ),
      ),
      locale: en,
    );
    expect(find.byTooltip('Hide goal'), findsNWidgets(2));
    expect(
      tester.getSemantics(find.byTooltip('Hide goal').last),
      containsSemantics(
        tooltip: 'Hide goal',
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(
      find.bySemanticsLabel('2/2, Goal, New camera, 3 of 10'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Hide goal').last);
    await tester.pumpAndSettle();
    expect(dismissed, ['b']);
    expect(find.byType(CreatorGoalDialog), findsNothing);
    semantics.dispose();
  });

  for (final (lines, goal, name) in [
    (1, _goal(current: 1200, target: 5000), 'New camera'),
    (
      2,
      _goal(
        kind: CreatorGoalKind.newSubPoints,
        current: 1200,
        target: 5000,
        description: '',
      ),
      'Objectif de nouveaux points d’abonnement',
    ),
  ]) {
    testWidgets('the close button clears the numbers and centres on a '
        '$lines-line header', (tester) async {
      await pumpLocalized(
        tester,
        Scaffold(
          body: CreatorGoalBanner(goals: () => [goal], onDismiss: (_) {}),
        ),
        size: const Size(360, 844),
      );
      await tester.pumpAndSettle();
      final close = tester.getRect(find.byTooltip('Masquer l’objectif'));
      final numbers = find.byType(RollingNumber);
      expect(close.left, greaterThanOrEqualTo(tester.getRect(numbers).right));
      final header = find
          .ancestor(of: numbers, matching: find.byType(Row))
          .last;
      expect(close.center.dy, moreOrLessEquals(tester.getCenter(header).dy));
      expect(
        tester.getSize(find.text(name)).height,
        lines == 1 ? lessThan(30) : greaterThan(30),
      );
    });
  }

  testWidgets('no close button without a way to dismiss', (tester) async {
    await pumpLocalized(
      tester,
      Scaffold(body: CreatorGoalBanner(goals: () => [_goal()])),
      locale: en,
    );
    expect(find.byTooltip('Hide goal'), findsNothing);
  });

  testWidgets('fits a 360 dp phone at twice the text size, in French', (
    tester,
  ) async {
    await pumpLocalized(
      tester,
      Scaffold(
        body: CreatorGoalBanner(
          goals: () => [
            _goal(id: 'a', kind: CreatorGoalKind.newSubPoints),
            _goal(id: 'b', current: 1000, target: 10000),
          ],
          onDismiss: (_) {},
        ),
      ),
      size: const Size(360, 740),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(find.byTooltip('Masquer l’objectif'), findsNWidgets(2));
    final close = tester.getSize(find.byTooltip('Masquer l’objectif').first);
    expect(close.width, greaterThanOrEqualTo(48));
    expect(close.height, greaterThanOrEqualTo(48));
  });

  group('goalReachedPresentation', () {
    GoalReachedPresentation at({
      bool routeCurrent = true,
      bool resumed = true,
      bool pip = false,
    }) => goalReachedPresentation(
      routeCurrent: routeCurrent,
      resumed: resumed,
      pip: pip,
    );

    test('a notice that never covers the video, in the foreground', () {
      expect(at(), GoalReachedPresentation.notice);
      expect(GoalReachedPresentation.values, [
        GoalReachedPresentation.notice,
        GoalReachedPresentation.none,
      ]);
    });

    test('nothing in picture-in-picture, the background or another screen', () {
      expect(at(pip: true), GoalReachedPresentation.none);
      expect(at(resumed: false), GoalReachedPresentation.none);
      expect(at(routeCurrent: false), GoalReachedPresentation.none);
    });
  });
}
