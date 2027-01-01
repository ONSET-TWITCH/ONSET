import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:onset/apis/twitch_points_service.dart';
import 'package:onset/apis/twitch_spade_service.dart';
import 'package:onset/l10n/l10n.dart';
import 'package:onset/models/stream.dart';
import 'package:onset/screens/channel/video/ivs_video.dart';
import 'package:onset/screens/channel/video/overlay_common.dart';
import 'package:onset/screens/channel/video/stores/ivs_video_store.dart';
import 'package:onset/screens/multistream/multistream_layout.dart';
import 'package:onset/screens/multistream/stores/multistream_store.dart';
import 'package:onset/services/bonus_collector.dart';
import 'package:onset/services/playback_focus.dart';
import 'package:onset/theme.dart';
import 'package:onset/utils/context_extensions.dart';
import 'package:onset/utils/settings_lookup.dart';
import 'package:onset/widgets/motion/reduce_motion.dart';
import 'package:onset/widgets/new_feature_pill.dart';
import 'package:onset/widgets/sheet/onset_sheet.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

const _shadows = [Shadow(blurRadius: 4)];

Future<void> openMultistream(BuildContext context, StreamTwitch first) {
  final twitchApi = context.twitchApi;
  final authStore = context.authStore;
  final settingsStore = context.settingsStore;
  final spadeService = context.read<TwitchSpadeService>();
  final pointsService = context.read<TwitchPointsService>();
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
            spadeService: spadeService,
            bonus: BonusCollector(
              pointsService: pointsService,
              channelId: stream.userId,
              channelLogin: stream.userLogin,
              token: () => authStore.twitchWebToken,
              enabled: () => settingsStore.autoClaimChannelPoints,
            ),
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
  static const _controlsStay = Duration(seconds: 4);
  static const _floatingBelow = 260.0;

  MultistreamStore get store => widget.store;

  Timer? _hideTimer;
  var _controls = true;
  var _enlarged = false;
  var _rotated = false;
  bool? _immersive;

  static const _hintStay = Duration(seconds: 8);
  late final _settings = maybeSettings(context);
  Timer? _hintTimer;

  bool get _hintDue =>
      store.tiles.length > 1 &&
      (_settings?.isNewFeature(NewFeature.multistreamListen.name) ?? false);

  void _hintSeen() {
    _hintTimer?.cancel();
    _settings?.markFeatureSeen(NewFeature.multistreamListen.name);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _hideTimer = Timer(_controlsStay, _hideControls);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) store.setBackground(true);
    if (state == AppLifecycleState.resumed) store.setBackground(false);
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _hintTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    if (_immersive ?? false) setImmersiveSystemUi(false);
    if (_rotated) releaseOrientation();
    store.dispose();
    if (PlaybackFocus.shared.top == null) unawaited(WakelockPlus.disable());
    super.dispose();
  }

  void _syncSystemUi({required bool immersive}) {
    if (_immersive == immersive) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _immersive == immersive) return;
      _immersive = immersive;
      setImmersiveSystemUi(immersive);
    });
  }

  void _hideControls() {
    _hideTimer?.cancel();
    if (mounted) setState(() => _controls = false);
  }

  void _showControls() {
    _hideTimer?.cancel();
    _hideTimer = Timer(_controlsStay, _hideControls);
    if (!_controls) setState(() => _controls = true);
  }

  void _tap(int index) {
    if (_hintDue && index != store.audible) _hintSeen();
    if (_controls && index == store.audible) {
      _hideControls();
    } else {
      store.listen(index);
      _showControls();
    }
  }

  Future<void> _add() async {
    final picked = await showOnsetSheet<StreamTwitch>(
      context: context,
      builder: (_) =>
          _AddSheet(load: widget.loadFollowed, skip: store.contains),
    );
    if (!mounted) return;
    if (picked != null) store.add(picked);
    _showControls();
  }

  Future<void> _rotate({required bool landscape}) async {
    _rotated = true;
    _showControls();
    if (landscape) return exitToPortrait();
    await enterLandscape();
  }

  Widget _bar(Size area, {required bool landscape}) {
    final l = context.l10n;
    return IconTheme.merge(
      data: const IconThemeData(shadows: _shadows),
      child: Row(
        children: [
          const BackButton(color: Colors.white),
          if (!landscape)
            Expanded(
              child: Semantics(
                header: true,
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.34,
                  child: Text(
                    l.multistreamTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(color: Colors.white),
                  ),
                ),
              ),
            ),
          if (canEnlarge(area, store.tiles.length))
            IconButton(
              tooltip: _enlarged ? l.multistreamSameSize : l.multistreamEnlarge,
              color: Colors.white,
              icon: Icon(
                _enlarged
                    ? Icons.grid_view_rounded
                    : Icons.view_sidebar_rounded,
              ),
              onPressed: () {
                setState(() => _enlarged = !_enlarged);
                _showControls();
              },
            ),
          IconButton(
            tooltip: landscape
                ? l.livePlayerExitLandscape
                : l.livePlayerEnterLandscape,
            color: Colors.white,
            icon: const Icon(Icons.screen_rotation_rounded),
            onPressed: () => _rotate(landscape: landscape),
          ),
          if (!store.isFull)
            IconButton(
              tooltip: l.multistreamAdd,
              color: Colors.white,
              icon: const Icon(Icons.add_rounded),
              onPressed: _add,
            ),
        ],
      ),
    );
  }

  Widget _tiles(Size area, {required bool controls, required bool floating}) {
    final count = store.tiles.length;
    final audible = store.audible;
    final offerAdd = count < 2 && !floating;
    final shown = offerAdd ? count + 1 : count;
    final large = offerAdd
        ? count == 1 && area.width > area.height
        : _enlarged && canEnlarge(area, count);
    final places = floating
        ? List.filled(count, Offset.zero & area)
        : large
        ? spotlightTiles(area, shown, audible)
        : gridTiles(area, shown);
    final duration = floating || reduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250);
    return Stack(
      children: [
        for (final (index, tile) in store.tiles.indexed)
          AnimatedPositioned.fromRect(
            key: ValueKey(tile.stream.userId),
            rect: places[index],
            duration: duration,
            curve: Curves.easeOutCubic,
            child: Offstage(
              offstage: floating && index != audible,
              child: _Tile(
                tile: tile,
                heard: index == audible,
                outlined: count > 1 && !floating,
                controls: controls,
                video:
                    widget.videoFor?.call(tile.player) ??
                    IvsTextureVideo(videoStore: tile.player),
                onTap: () => _tap(index),
                onRemove: () {
                  store.remove(index);
                  _showControls();
                },
              ),
            ),
          ),
        if (offerAdd)
          Positioned.fromRect(
            rect: places.last,
            child: _AddTile(onTap: _add),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final landscape = size.width > size.height;
    final floating = size.shortestSide < _floatingBelow;
    final accessible = MediaQuery.accessibleNavigationOf(context);
    _syncSystemUi(immersive: landscape);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Semantics(
        namesRoute: true,
        explicitChildNodes: true,
        label: context.l10n.multistreamTitle,
        child: Scaffold(
          backgroundColor: Colors.black,
          body: SafeArea(
            bottom: !landscape,
            child: LayoutBuilder(
              builder: (context, constraints) => Observer(
                builder: (_) {
                  final controls =
                      !floating &&
                      (_controls || accessible || store.tiles.isEmpty);
                  final barHeight = landscape || floating
                      ? 0.0
                      : kToolbarHeight;
                  final area = Size(
                    constraints.maxWidth,
                    constraints.maxHeight - barHeight,
                  );
                  return Stack(
                    children: [
                      Positioned.fill(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          excludeFromSemantics: true,
                          onTap: _controls ? _hideControls : _showControls,
                        ),
                      ),
                      Positioned.fill(
                        top: barHeight,
                        child: _tiles(
                          area,
                          controls: controls,
                          floating: floating,
                        ),
                      ),
                      Positioned(
                        top: 0,
                        left: 0,
                        right: landscape ? null : 0,
                        height: kToolbarHeight,
                        child: _Fading(
                          shown: controls || (!landscape && !floating),
                          child: _bar(area, landscape: landscape),
                        ),
                      ),
                      if (!floating && _hintDue)
                        _ListenHint(
                          onShown: () =>
                              _hintTimer ??= Timer(_hintStay, _hintSeen),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ListenHint extends StatefulWidget {
  const _ListenHint({required this.onShown});

  final VoidCallback onShown;

  @override
  State<_ListenHint> createState() => _ListenHintState();
}

class _ListenHintState extends State<_ListenHint> {
  @override
  void initState() {
    super.initState();
    widget.onShown();
  }

  @override
  Widget build(BuildContext context) => Positioned(
    left: 16,
    right: 16,
    bottom: 16,
    child: IgnorePointer(
      child: Center(
        child: Semantics(
          liveRegion: true,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: context.onsetColors.accent,
              borderRadius: BorderRadius.circular(OnsetTokens.radiusPill),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Text(
                context.l10n.multistreamListenHint,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: OnsetTokens.backgroundDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Fading extends StatelessWidget {
  const _Fading({required this.shown, required this.child});

  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: !shown,
    child: AnimatedOpacity(
      opacity: shown ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      child: child,
    ),
  );
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(2),
    child: Material(
      color: Colors.white10,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  spacing: 6,
                  children: [
                    const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                    Text(
                      context.l10n.multistreamAdd,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.tile,
    required this.heard,
    required this.outlined,
    required this.controls,
    required this.video,
    required this.onTap,
    required this.onRemove,
  });

  final MultistreamTile tile;
  final bool heard;
  final bool outlined;
  final bool controls;
  final Widget video;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = tile.stream.userName;
    final accent = SheetColors.accentOf(context);
    return Padding(
      padding: const EdgeInsets.all(1),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border.all(
            color: heard && outlined ? accent : Colors.transparent,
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
                onTap: onTap,
                child: ExcludeSemantics(child: video),
              ),
            ),
            Positioned(
              left: 8,
              right: 8,
              bottom: 6,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: _Fading(
                    shown: controls,
                    child: Row(
                      spacing: 4,
                      children: [
                        Icon(
                          heard
                              ? Icons.volume_up_rounded
                              : Icons.volume_off_rounded,
                          size: 16,
                          color: Colors.white,
                          shadows: _shadows,
                        ),
                        Flexible(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              shadows: _shadows,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: _Fading(
                shown: controls,
                child: IconButton(
                  tooltip: l.multistreamRemove(name: name),
                  color: Colors.white,
                  icon: const Icon(Icons.close_rounded, shadows: _shadows),
                  onPressed: onRemove,
                ),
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
