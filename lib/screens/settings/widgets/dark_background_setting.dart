import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/screens/settings/widgets/accent_color_setting.dart';
import 'package:onset/screens/settings/widgets/settings_kit.dart';
import 'package:onset/screens/settings/widgets/settings_list_select.dart';
import 'package:onset/theme.dart';

enum _Ground { standard, black, custom }

class DarkBackgroundSetting extends StatefulWidget {
  const DarkBackgroundSetting({super.key, required this.settingsStore});

  final SettingsStore settingsStore;

  @override
  State<DarkBackgroundSetting> createState() => _DarkBackgroundSettingState();
}

class _DarkBackgroundSettingState extends State<DarkBackgroundSetting> {
  static const _black = Color(0xFF000000);
  var _custom = const Color(0xFF12101F);

  SettingsStore get settingsStore => widget.settingsStore;

  _Ground get _ground => switch (Color(settingsStore.darkBackground)) {
    OnsetTokens.backgroundDark => _Ground.standard,
    _black => _Ground.black,
    _ => _Ground.custom,
  };

  void _pick(Color color) {
    if (_ground == _Ground.custom) _custom = Color(settingsStore.darkBackground);
    settingsStore.darkBackground = color.toARGB32();
  }

  @override
  Widget build(BuildContext context) => Observer(
    builder: (context) {
      final l = context.l10n;
      final ground = _ground;
      return Column(
        children: [
          SettingsListSelect(
            title: l.settingsDarkBackground,
            subtitle: l.settingsDarkBackgroundDetail,
            value: ground,
            values: _Ground.values,
            labelOf: (option) => switch (option) {
              _Ground.standard => l.settingsDarkBackgroundStandard,
              _Ground.black => l.settingsDarkBackgroundBlack,
              _Ground.custom => l.settingsDarkBackgroundCustom,
            },
            onChanged: (option) => _pick(switch (option) {
              _Ground.standard => OnsetTokens.backgroundDark,
              _Ground.black => _black,
              _Ground.custom => _custom,
            }),
          ),
          if (ground == _Ground.custom) ...[
            Divider(
              height: OnsetTokens.hairlineWidth,
              thickness: OnsetTokens.hairlineWidth,
              color: SettingsColors.of(context).hairline,
            ),
            SettingsColorRow(
              title: l.settingsDarkBackgroundColor,
              semanticsLabel: l.settingsDarkBackgroundChange,
              color: Color(settingsStore.darkBackground),
              onTap: () => showColorPicker(
                context,
                title: l.settingsDarkBackgroundColor,
                initial: Color(settingsStore.darkBackground),
                onPicked: _pick,
                shownAs: readableDarkGround,
              ),
            ),
          ],
        ],
      );
    },
  );
}
