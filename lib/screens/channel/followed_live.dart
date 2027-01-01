import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';
import 'package:onset/models/stream.dart';
import 'package:onset/screens/channel/followed_channels_drawer.dart';
import 'package:onset/screens/home/stream_list/stores/stream_list_store.dart';
import 'package:onset/utils/context_extensions.dart';

const _freshFor = Duration(minutes: 5);
const _retryAfter = Duration(seconds: 10);

ListStore? _store;
String? _viewer;

List<StreamTwitch> followedLive(BuildContext context) {
  final auth = context.authStore;
  final viewer = auth.isLoggedIn ? auth.user.details?.id : null;
  if (viewer != _viewer) {
    _store?.dispose();
    _store = null;
    _viewer = viewer;
  }
  if (viewer == null) return const [];
  final store = _store ??= ListStore(
    listType: ListType.followed,
    authStore: auth,
    settingsStore: context.settingsStore,
    twitchApi: context.twitchApi,
  );
  final age = clock.now().difference(store.lastTimeRefreshed);
  if (age >= (store.error == null ? _freshFor : _retryAfter)) {
    store.lastTimeRefreshed = clock.now();
    unawaited(store.refreshStreams());
  }
  return followedDrawerSections(
    pinned: store.allPinnedChannels.whereType<StreamTwitch>(),
    streams: store.streams,
    offline: const [],
  ).live;
}
