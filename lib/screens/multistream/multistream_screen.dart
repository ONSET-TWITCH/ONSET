import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/stream.dart';
import 'package:onset/screens/channel/video/ivs_video.dart';
import 'package:onset/screens/channel/video/stores/ivs_video_store.dart';
import 'package:onset/screens/multistream/stores/multistream_store.dart';
import 'package:onset/services/playback_focus.dart';
import 'package:onset/utils/context_extensions.dart';
import 'package:onset/widgets/sheet/onset_sheet.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

Future<void> openMultistream(BuildContext context, StreamTwitch first) {
  final twitchApi = context.twitchApi;
  final authStore = context.authStore;
  final settingsStore = context.settingsStore;
  context.miniPlayerStore.close();
  if (settingsStore.keepScreenAwake) unawaited(WakelockPlus.enable());
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => MultistreamScreen(
        store: MultistreamStore(
          createPlayer: (stream) => IvsVideoStore(
            userLogin: stream.userLogin,
            userId: stream.userId,
            twitchApi: twitchApi,
            authStore: authStore,
            settingsStore: settingsStore,
            syncsChatDelay: false,
          ),
        )..add(first),
        loadFollowed: () async {
          final id = authStore.user.details?.id;
          if (id == null) return const [];
          return (await twitchApi.getFollowedStreams(id: id, first: 100)).data;
        },
      ),
    ),
  );
}

class MultistreamScreen extends StatefulWidget {
  const MultistreamScreen({
    super.key,
    required this.store,
    required this.loadFollowed,
    this.videoFor,
  });

  final MultistreamStore store;
  final Future<List<StreamTwitch>> Function() loadFollowed;
  final Widget Function(IvsVideoStore player)? videoFor;

  @override
  State<MultistreamScreen> createState() => _MultistreamScreenState();
}

class _MultistreamScreenState extends State<MultistreamScreen>
    with WidgetsBindingObserver {
  MultistreamStore get store => widget.store;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) store.setBackground(true);
    if (state == AppLifecycleState.resumed) store.setBackground(false);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    store.dispose();
    if (PlaybackFocus.shared.top == null) unawaited(WakelockPlus.disable());
    super.dispose();
  }

  Future<void> _add() async {
    final picked = await showOnsetSheet<StreamTwitch>(
      context: context,
      builder: (_) =>
          _AddSheet(load: widget.loadFollowed, skip: store.contains),
    );
    if (picked != null) store.add(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(l.multistreamTitle),
        actions: [
          Observer(
            builder: (_) => store.isFull
                ? const SizedBox.shrink()
                : IconButton(
                    tooltip: l.multistreamAdd,
                    icon: const Icon(Icons.add_rounded),
                    onPressed: _add,
                  ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => Observer(
            builder: (_) {
              final count = store.tiles.length;
              final landscape = constraints.maxWidth > constraints.maxHeight;
              final columns = count <= 1 || (count == 2 && !landscape) ? 1 : 2;
              final rows = (count / columns).ceil().clamp(1, 2);
              final cellWidth = constraints.maxWidth / columns;
              final cellHeight = constraints.maxHeight / rows;
              final width = cellWidth * 9 / 16 <= cellHeight
                  ? cellWidth
                  : cellHeight * 16 / 9;
              return Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    for (final (index, tile) in store.tiles.indexed)
                      SizedBox(
                        width: width,
                        height: width * 9 / 16,
                        child: _Tile(
                          tile: tile,
                          heard: index == store.audible,
                          video:
                              widget.videoFor?.call(tile.player) ??
                              IvsTextureVideo(videoStore: tile.player),
                          onListen: () => store.listen(index),
                          onRemove: () => store.remove(index),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.tile,
    required this.heard,
    required this.video,
    required this.onListen,
    required this.onRemove,
  });

  final MultistreamTile tile;
  final bool heard;
  final Widget video;
  final VoidCallback onListen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = tile.stream.userName;
    final accent = SheetColors.accentOf(context);
    return Padding(
      padding: const EdgeInsets.all(2),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(
            color: heard ? accent : Colors.transparent,
            width: 2,
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Semantics(
              button: !heard,
              label: heard
                  ? l.multistreamHeard(name: name)
                  : l.multistreamListen(name: name),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onListen,
                child: ExcludeSemantics(child: video),
              ),
            ),
            Positioned(
              left: 8,
              bottom: 6,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Row(
                    spacing: 4,
                    children: [
                      Icon(
                        heard
                            ? Icons.volume_up_rounded
                            : Icons.volume_off_rounded,
                        size: 16,
                        color: Colors.white,
                        shadows: const [Shadow(blurRadius: 4)],
                      ),
                      Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          shadows: [Shadow(blurRadius: 4)],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: IconButton(
                tooltip: l.multistreamRemove(name: name),
                color: Colors.white,
                icon: const Icon(
                  Icons.close_rounded,
                  shadows: [Shadow(blurRadius: 4)],
                ),
                onPressed: onRemove,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddSheet extends StatefulWidget {
  const _AddSheet({required this.load, required this.skip});

  final Future<List<StreamTwitch>> Function() load;
  final bool Function(String userId) skip;

  @override
  State<_AddSheet> createState() => _AddSheetState();
}

class _AddSheetState extends State<_AddSheet> {
  late final _streams = widget.load();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = SheetColors.of(context);
    Widget message(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Text(text, style: SheetText.body.copyWith(color: colors.body)),
    );
    return FutureBuilder<List<StreamTwitch>>(
      future: _streams,
      builder: (context, snapshot) {
        if (snapshot.hasError) return message(l.multistreamLoadFailed);
        final streams = snapshot.data;
        if (streams == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final free = [
          for (final stream in streams)
            if (!widget.skip(stream.userId)) stream,
        ];
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                l.multistreamAdd,
                style: SheetText.title.copyWith(color: colors.text),
              ),
            ),
            if (free.isEmpty)
              message(l.multistreamNoneLive)
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final stream in free)
                      SheetRow(
                        label: stream.userName,
                        detail: stream.gameName,
                        onTap: () => Navigator.pop(context, stream),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}
