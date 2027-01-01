import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/screens/settings/widgets/settings_glyph.dart';
import 'package:onset/screens/settings/widgets/settings_kit.dart';
import 'package:onset/stores/update_offer_store.dart';
import 'package:onset/utils/settings_lookup.dart';
import 'package:onset/widgets/onset_update_prompt.dart';
import 'package:provider/provider.dart';

bool updateWaiting(BuildContext context) =>
    maybeSettings(context)?.updateNotice != UpdateNotice.off &&
    context.read<UpdateOfferStore?>()?.current != null;

class UpdateAvailableRow extends StatelessWidget {
  const UpdateAvailableRow({super.key});

  @override
  Widget build(BuildContext context) => Observer(
    builder: (context) {
      final offers = context.read<UpdateOfferStore?>();
      final update = offers?.current;
      if (offers == null || update == null) return const SizedBox.shrink();
      return SettingsRow(
        glyph: SettingsGlyphKind.update,
        title: context.l10n.updateAvailable,
        subtitle: Text(context.l10n.updatesBuild(build: update.release.build)),
        strong: true,
        end: SettingsRowEnd.chevron,
        onTap: () => unawaited(showUpdateSheet(context, offers)),
      );
    },
  );
}
