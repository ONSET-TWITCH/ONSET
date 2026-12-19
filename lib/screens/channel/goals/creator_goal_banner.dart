import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/creator_goal.dart';
import 'package:onset/screens/channel/community_highlights/widgets/highlight_card_shell.dart';
import 'package:onset/utils/context_extensions.dart';
import 'package:onset/widgets/motion/motion.dart';
import 'package:onset/widgets/motion/reduce_motion.dart';
import 'package:onset/widgets/motion/rolling_number.dart';
import 'package:onset/widgets/sheet/onset_sheet.dart';
import 'package:onset/widgets/sheet/sheet_glyph.dart';

String creatorGoalTitle(AppLocalizations l, CreatorGoalKind kind) =>
    switch (kind) {
      CreatorGoalKind.subs => l.goalKindSubs,
      CreatorGoalKind.subPoints => l.goalKindSubPoints,
      CreatorGoalKind.newSubs => l.goalKindNewSubs,
      CreatorGoalKind.newSubPoints => l.goalKindNewSubPoints,
      CreatorGoalKind.followers => l.goalKindFollowers,
      CreatorGoalKind.bits => l.goalKindBits,
      CreatorGoalKind.other => l.goalKindOther,
    };

class CreatorGoalBanner extends StatelessWidget {
  const CreatorGoalBanner({super.key, required this.goals, this.onDismiss});

  final List<CreatorGoal> Function() goals;
  final ValueChanged<String>? onDismiss;

  static const maxShown = 2;

  @override
  Widget build(BuildContext context) => Observer(
    warnWhenNoObservables: false,
    builder: (context) {
      final all = goals();
      if (all.isEmpty) return const SizedBox.shrink();
      final shown = all.take(maxShown).toList();
      return Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            for (final (index, goal) in shown.indexed)
              CreatorGoalRow(
                key: ValueKey(goal.id),
                goal: goal,
                ordinal: all.length > 1 ? index + 1 : null,
                count: all.length,
                onDismiss: switch (onDismiss) {
                  final dismiss? => () => dismiss(goal.id),
                  null => null,
                },
              ),
          ],
        ),
      );
    },
  );
}

class CreatorGoalRow extends StatelessWidget {
  const CreatorGoalRow({
    super.key,
    required this.goal,
    this.ordinal,
    this.count = 1,
    this.onDismiss,
  });

  final CreatorGoal goal;
  final int? ordinal;
  final int count;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = SheetColors.of(context);
    final live = context.onsetColors.live;
    final reached = goal.isReached;
    final title = reached
        ? l.goalReachedTitle
        : goal.description.isEmpty
        ? null
        : l.goalKindOther;
    final name = goal.description.isEmpty
        ? creatorGoalTitle(l, goal.kind)
        : goal.description;
    final ordinalText = switch (ordinal) {
      final index? => l.goalOrdinal(index: index, count: count),
      null => null,
    };
    final progress = l.goalProgress(current: goal.current, target: goal.target);
    const numbersStyle = TextStyle(fontSize: 12.5, height: 1.2);
    final numbers = ExcludeSemantics(
      child: reached
          ? Text(
              l.goalReachedTitle,
              style: SheetText.tabular(
                numbersStyle.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.text,
                ),
              ),
            )
          : RollingNumber(
              progress,
              style: numbersStyle.copyWith(
                fontWeight: FontWeight.w400,
                color: colors.secondary,
              ),
            ),
    );
    final bar = _GoalBar(progress: goal.progress, reached: reached);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide =
            constraints.maxWidth >= MediaQuery.textScalerOf(context).scale(300);
        return HighlightCardShell(
          icon: Icons.flag_rounded,
          glyph: reached ? SheetGlyphKind.check : SheetGlyphKind.flag,
          accent: reached ? live : null,
          tint: reached ? live.withValues(alpha: 0.14) : null,
          title: '',
          status: Row(
            spacing: 8,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: ExcludeSemantics(
                    child: Text(
                      name,
                      maxLines: goal.description.isEmpty ? 6 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: SheetText.body.copyWith(
                        color: colors.text,
                        height: 1.3,
                      ),
                    ),
                  ),
                ),
              ),
              if (wide) numbers,
            ],
          ),
          semanticsLabel: [?ordinalText, ?title, name, progress].join(', '),
          expanded: false,
          onToggle: () {
            HapticFeedback.selectionClick();
            showCreatorGoalDetails(context, goal);
          },
          onDismiss: onDismiss,
          dismissTooltip: l.goalHide,
          headline: wide
              ? bar
              : Row(
                  spacing: 10,
                  children: [
                    Expanded(child: bar),
                    numbers,
                  ],
                ),
        );
      },
    );
  }
}

class _GoalBar extends StatelessWidget {
  const _GoalBar({required this.progress, required this.reached});

  final double progress;
  final bool reached;

  @override
  Widget build(BuildContext context) {
    final colors = SheetColors.of(context);
    final duration = motionDuration(context, const Duration(milliseconds: 420));
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(
          end: reached ? context.onsetColors.live : colors.secondary,
        ),
        duration: duration,
        curve: OnsetMotion.standard,
        builder: (context, color, _) => TweenAnimationBuilder<double>(
          tween: Tween(end: progress),
          duration: duration,
          curve: OnsetMotion.standard,
          builder: (context, value, _) => LinearProgressIndicator(
            value: value,
            minHeight: 4,
            color: color,
            backgroundColor: colors.ring,
          ),
        ),
      ),
    );
  }
}

enum GoalReachedPresentation { notice, none }

GoalReachedPresentation goalReachedPresentation({
  required bool routeCurrent,
  required bool resumed,
  required bool pip,
}) => !routeCurrent || !resumed || pip
    ? GoalReachedPresentation.none
    : GoalReachedPresentation.notice;

Future<void> showCreatorGoalDetails(BuildContext context, CreatorGoal goal) =>
    showDialog<void>(
      context: context,
      builder: (context) => CreatorGoalDialog(goal: goal),
    );

class CreatorGoalDialog extends StatelessWidget {
  const CreatorGoalDialog({super.key, required this.goal});

  final CreatorGoal goal;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = SheetColors.of(context);
    final reached = goal.isReached;
    return OnsetDialog(
      title: reached ? l.goalReachedTitle : creatorGoalTitle(l, goal.kind),
      message: reached ? l.goalReachedBody : null,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (goal.description.isNotEmpty)
            Text(
              goal.description,
              style: SheetText.row.copyWith(color: colors.text),
            ),
          _GoalBar(progress: goal.progress, reached: reached),
          Text(
            l.goalProgress(current: goal.current, target: goal.target),
            style: SheetText.rowDetail.copyWith(color: colors.secondary),
          ),
        ],
      ),
      actions: [
        SheetButton(
          label: l.commonClose,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }
}
