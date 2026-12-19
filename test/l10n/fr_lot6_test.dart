import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onset/models/creator_goal.dart';
import 'package:onset/screens/channel/goals/creator_goal_banner.dart';
import 'package:onset/screens/home/search/search.dart';

import '../helpers/l10n.dart';

CreatorGoal _goal(
  String id,
  CreatorGoalKind kind, {
  int current = 420,
  String description = 'Nouvelle caméra',
  CreatorGoalState state = CreatorGoalState.active,
}) => CreatorGoal(
  id: id,
  kind: kind,
  state: state,
  description: description,
  current: current,
  target: 1000,
);

Map<String, Widget Function()> lot6Screens() => {
  'the goal banner': () => Scaffold(
    body: CreatorGoalBanner(
      goals: () => [
        _goal('a', CreatorGoalKind.newSubPoints),
        _goal('b', CreatorGoalKind.followers),
      ],
      onDismiss: (_) {},
    ),
  ),
  'the goal banner without a description in a 256 dp side chat': () => Scaffold(
    body: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 256,
        child: CreatorGoalBanner(
          goals: () => [
            _goal('a', CreatorGoalKind.newSubPoints, description: ''),
            _goal('b', CreatorGoalKind.followers, description: ''),
          ],
          onDismiss: (_) {},
        ),
      ),
    ),
  ),
  'a reached goal in a 256 dp side chat': () => Scaffold(
    body: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 256,
        child: CreatorGoalBanner(
          goals: () => [
            _goal('a', CreatorGoalKind.subs, current: 1000),
            _goal('b', CreatorGoalKind.followers),
          ],
          onDismiss: (_) {},
        ),
      ),
    ),
  ),
  'a reached goal without a description in a 256 dp side chat': () => Scaffold(
    body: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 256,
        child: CreatorGoalBanner(
          goals: () => [
            _goal(
              'a',
              CreatorGoalKind.newSubPoints,
              current: 1000,
              description: '',
              state: CreatorGoalState.reached,
            ),
            _goal('b', CreatorGoalKind.followers, description: ''),
          ],
          onDismiss: (_) {},
        ),
      ),
    ),
  ),
  'the search tag link': () => Scaffold(
    body: Center(
      child: SearchTagLink(tag: 'Speedrun', onOpen: () {}),
    ),
  ),
  'the goal reached dialog': () => Scaffold(
    body: CreatorGoalDialog(
      goal: _goal('a', CreatorGoalKind.subs, current: 1000),
    ),
  ),
};

void main() {
  for (final (sizeName, size) in frenchScreenSizes) {
    for (final scale in frenchTextScales) {
      final at = '$sizeName, text ×$scale';
      for (final MapEntry(key: name, value: build) in lot6Screens().entries) {
        testWidgets('$name, $at', (tester) async {
          await pumpLocalized(tester, build(), size: size, textScale: scale);
          await tester.pumpAndSettle();
          await expectFrenchThroughout(
            tester,
            '$name, $at',
            content: const ['Nouvelle caméra', 'Speedrun'],
          );
        });
      }
    }
  }
}
