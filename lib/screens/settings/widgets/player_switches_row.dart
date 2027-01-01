import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:onset/l10n/enum_labels.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/screens/settings/widgets/settings_glyph.dart';
import 'package:onset/screens/settings/widgets/settings_kit.dart';
import 'package:onset/services/player_switch_log.dart';
import 'package:onset/widgets/sheet/onset_sheet.dart';

class PlayerSwitchesRow extends StatelessWidget {
  const PlayerSwitchesRow({super.key});

  Future<void> _open(BuildContext context) async {
    final entries = await PlayerSwitchLog.read();
    if (!context.mounted) return;
    await showOnsetSheet<void>(
      context: context,
      builder: (context) => _PlayerSwitches(entries: entries),
    );
  }

  @override
  Widget build(BuildContext context) => SettingsRow(
    glyph: SettingsGlyphKind.list,
    title: context.l10n.playerSwitches,
    subtitle: Text(context.l10n.playerSwitchesDetail),
    end: SettingsRowEnd.chevron,
    onTap: () => _open(context),
  );
}

class _PlayerSwitches extends StatelessWidget {
  const _PlayerSwitches({required this.entries});

  final List<PlayerSwitch> entries;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = SheetColors.of(context);
    final when = DateFormat.yMMMd().add_jm();
    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Semantics(
          header: true,
          child: Text(
            l.playerSwitches,
            style: SheetText.subtitle.copyWith(color: colors.text),
          ),
        ),
        const SizedBox(height: 14),
        if (entries.isEmpty)
          Text(
            l.playerSwitchesEmpty,
            style: SheetText.body.copyWith(color: colors.secondary),
          ),
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  '${entry.channel} · ${when.format(entry.at)}',
                  style: SheetText.body.copyWith(color: colors.text),
                ),
                Text(
                  [
                    entry.reason.label(l),
                    if (entry.detail.isNotEmpty) entry.detail,
                  ].join(' · '),
                  style: SheetText.rowDetail.copyWith(color: colors.secondary),
                ),
              ],
            ),
          ),
        if (entries.isNotEmpty)
          SettingsButton(
            label: l.playerSwitchesClear,
            onPressed: () {
              unawaited(PlayerSwitchLog.clear());
              Navigator.pop(context);
            },
          ),
      ],
    );
  }
}
