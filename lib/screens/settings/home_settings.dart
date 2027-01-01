import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/l10n/enum_labels.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/screens/settings/stores/settings_store.dart';
import 'package:onset/screens/settings/widgets/settings_kit.dart';
import 'package:onset/screens/settings/widgets/settings_list_select.dart';
import 'package:onset/screens/settings/widgets/settings_list_switch.dart';
import 'package:onset/screens/settings/widgets/settings_page.dart';

class HomeSettings extends StatelessWidget {
  const HomeSettings({super.key, required this.settingsStore});

  final SettingsStore settingsStore;

  @override
  Widget build(BuildContext context) => Observer(
    builder: (context) {
      final l = context.l10n;
      Widget section(HomeSection section, {String? detail}) =>
          SettingsListSwitch(
            title: section.label(l),
            subtitle: detail == null ? null : Text(detail),
            value: settingsStore.showsHomeSection(section),
            onChanged: (shown) =>
                settingsStore.showHomeSection(section, shown: shown),
          );
      return SettingsGroupsView(
        children: [
          SettingsGroup(
            title: l.settingsStreamCard,
            children: [
              SettingsListSelect(
                title: l.settingsThumbnails,
                value: settingsStore.thumbnailSize,
                values: ThumbnailSize.values,
                labelOf: (size) => size.label(l),
                onChanged: (size) => settingsStore.thumbnailSize = size,
              ),
              section(HomeSection.tags),
            ],
          ),
          SettingsGroup(
            title: l.settingsHomeTop,
            children: [
              SettingsListSwitch(
                title: l.settingsCompactHeader,
                subtitle: Text(l.settingsCompactHeaderDetail),
                value: settingsStore.compactHeader,
                onChanged: (compact) => settingsStore.compactHeader = compact,
              ),
              section(HomeSection.filters, detail: l.homeSectionFiltersDetail),
              section(HomeSection.live),
              section(HomeSection.clips),
            ],
          ),
          SettingsGroup(
            title: l.shellFeedFollowing,
            children: [
              SettingsListSelect(
                title: l.continueWatchingTitle,
                value: settingsStore.continueWatchingPlace,
                values: ContinueWatchingPlace.values,
                labelOf: (place) => place.label(l),
                onChanged: (place) =>
                    settingsStore.continueWatchingPlace = place,
              ),
              section(HomeSection.videos),
              section(HomeSection.categories),
              section(HomeSection.offline),
            ],
          ),
          SettingsGroup(
            title: l.shellFeedClips,
            children: [
              SettingsListSwitch(
                title: l.settingsFollowedClipsFirst,
                subtitle: Text(l.settingsFollowedClipsFirstDetail),
                value: settingsStore.followedClipsFirst,
                onChanged: (first) => settingsStore.followedClipsFirst = first,
              ),
            ],
          ),
        ],
      );
    },
  );
}
