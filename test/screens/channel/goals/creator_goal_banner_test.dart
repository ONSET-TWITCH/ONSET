import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobx/mobx.dart';
import 'package:onset/models/creator_goal.dart';
import 'package:onset/screens/channel/goals/creator_goal_banner.dart';

import '../../../helpers/l10n.dart';

CreatorGoal _goal({
  String id = 'g',
  CreatorGoalKind kind = CreatorGoalKind.subs,
  CreatorGoalState state = CreatorGoalState.active,
  int current = 3,
  int target = 10,
}) => CreatorGoal(
  id: id,
  kind: kind,
  state: state,
  description: 'New camera',
  current: current,
  target: target,
);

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
    expect(find.text('Sub goal'), findsOneWidget);
    expect(find.text('3 of 10'), findsOneWidget);
  });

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
      tester.widget<Icon>(find.byIcon(Icons.check_circle_rounded)).color,
      live,
    );
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .color,
      live,
    );
  });

  testWidgets('numbers goals when several run at once', (tester) async {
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
    expect(find.text('1/2 · Sub goal'), findsOneWidget);
    expect(find.text('2/2 · Follower goal'), findsOneWidget);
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

    await tester.tap(find.byType(CreatorGoalRow));
    await tester.pumpAndSettle();
    expect(find.byType(CreatorGoalDialog), findsOneWidget);
    expect(find.text('New camera'), findsOneWidget);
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

  group('goalReachedPresentation', () {
    GoalReachedPresentation at({
      bool routeCurrent = true,
      bool resumed = true,
      bool pip = false,
      bool fullScreen = false,
      bool typing = false,
    }) => goalReachedPresentation(
      routeCurrent: routeCurrent,
      resumed: resumed,
      pip: pip,
      fullScreen: fullScreen,
      typing: typing,
    );

    test('a dialog only in the portrait channel, in the foreground', () {
      expect(at(), GoalReachedPresentation.dialog);
    });

    test('nothing in picture-in-picture, the background or another screen', () {
      expect(at(pip: true), GoalReachedPresentation.none);
      expect(at(resumed: false), GoalReachedPresentation.none);
      expect(at(routeCurrent: false), GoalReachedPresentation.none);
      expect(at(pip: true, fullScreen: true), GoalReachedPresentation.none);
    });

    test(
      'a notice that does not cover the video in full screen or while typing',
      () {
        expect(at(fullScreen: true), GoalReachedPresentation.notice);
        expect(at(typing: true), GoalReachedPresentation.notice);
      },
    );
  });
}
