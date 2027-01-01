import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The channel screen's code without comments or white space, so the checks
/// below look at what it does, not at how it is written or explained. String
/// literals are kept as they are: a `//` in a URL is not a comment.
String _code(String source) => (_Stripper(source)..code()).out.toString();

class _Stripper {
  _Stripper(this.source);

  final String source;
  final out = StringBuffer();
  var i = 0;

  bool at(String token) => source.startsWith(token, i);

  /// Copies code without comments or white space, up to an unmatched
  /// [until].
  void code({String? until}) {
    var braces = 0;
    while (i < source.length) {
      if (until != null && braces == 0 && at(until)) return;
      if (at('//')) {
        while (i < source.length && source[i] != '\n') {
          i++;
        }
      } else if (at('/*')) {
        var depth = 0;
        do {
          if (at('/*')) {
            depth++;
            i += 2;
          } else if (at('*/')) {
            depth--;
            i += 2;
          } else {
            i++;
          }
        } while (depth > 0 && i < source.length);
      } else if (at("'") || at('"') || _rawString()) {
        string();
      } else if (RegExp(r'\s').hasMatch(source[i])) {
        i++;
      } else {
        if (source[i] == '{') braces++;
        if (source[i] == '}') braces--;
        out.write(source[i++]);
      }
    }
  }

  /// `r'…'`, not the end of a word such as `bar'`.
  bool _rawString() =>
      (at("r'") || at('r"')) &&
      (i == 0 || !RegExp(r'[\w$]').hasMatch(source[i - 1]));

  /// Copies the string literal opened at [i] (quoted, raw, triple), its
  /// interpolations read as code.
  void string() {
    final raw = at('r');
    if (raw) out.write(source[i++]);
    final quote = at("'''") || at('"""')
        ? source.substring(i, i + 3)
        : source[i];
    out.write(quote);
    i += quote.length;
    while (i < source.length && !at(quote)) {
      if (!raw && at(r'\')) {
        out.write(source.substring(i, i + 2));
        i += 2;
      } else if (!raw && at(r'${')) {
        out.write(r'${');
        i += 2;
        code(until: '}');
        if (i < source.length) out.write(source[i++]);
      } else {
        out.write(source[i++]);
      }
    }
    out.write(quote);
    i += quote.length;
  }
}

/// The channel screen cannot be pumped in a test (live chat sockets, the
/// native player, some twenty services), so these guard how it is put
/// together; what each part does is tested with the part
/// (content_warning_gate_test, the player stores' tests).
void main() {
  test('comments go, strings stay as they are', () {
    expect(
      _code(
        "final url = 'https://twitch.tv'; // a link\n"
        '/* a /* nested */ note */ go(r"//raw", "\${a /* b */}", bar);',
      ),
      "finalurl='https://twitch.tv';go(r\"//raw\",\"\${a}\",bar);",
    );
    expect(_code("call('''it's // kept''')"), "call('''it's // kept''')");
  });

  final code = _code(
    File('lib/screens/channel/channel.dart').readAsStringSync(),
  );

  int count(String needle) => needle.allMatches(code).length;

  test('one content warning, keyed, around the video in every layout', () {
    expect(count('ContentWarningGate('), 1);
    expect(code, contains('ContentWarningGate(key:_contentGateKey,'));
    // Portrait and side chat, and full screen (a saved choice: a channel
    // can open straight into it).
    expect(code, contains('finalvideo=gated('));
    expect(code, contains('settingsStore.fullScreen?gated('));
    expect(code, contains('onStateChanged:_onContentGate,'));
  });

  test('watch time: counted by the player itself, or here for the others, '
      'and never for a stream another player covers', () {
    expect(code, contains('spadeService:context.read<TwitchSpadeService>(),'));
    expect(
      code,
      contains('if(storeisIvsVideoStore)return;_watchTime=WatchTime('),
    );
    expect(
      code,
      contains('if(!store.paused)unawaited(store.updateStreamInfo());'),
    );
    expect(
      _code(
        File(
          'lib/screens/channel/video/stores/ivs_video_store.dart',
        ).readAsStringSync(),
      ),
      contains('refreshStream:refreshMissingStreamInfo,'),
    );
  });

  test('web player: only its page says it is paused, never a Twitch answer '
      'about the stream', () {
    final web = _code(
      File(
        'lib/screens/channel/video/stores/video_store.dart',
      ).readAsStringSync(),
    );
    final refresh = web.substring(
      web.indexOf('_updateStreamInfoInternal()async{'),
      web.indexOf('voidhandleToggleOverlay()'),
    );
    expect(refresh, contains('if(eis!ApiException||e.statusCode!=404){'));
    expect(refresh, isNot(contains('_paused=')));
    expect(
      code,
      contains(
        'if(storeisIvsVideoStore)store.setFocusSuppressed(true);if(vod!=null){',
      ),
    );
    expect(
      code,
      contains('store.setFocusSuppressed(vod!=null,stillWatching:true);'),
    );
  });

  test('the automatic bonus goes on in the mini player and in the background, '
      'where the channel page no longer collects it', () {
    expect(
      code,
      contains(
        'enabled:()=>settings.autoClaimChannelPoints&&'
        '(mini.userId==channelId||'
        'WidgetsBinding.instance.lifecycleState==AppLifecycleState.paused),',
      ),
    );
  });

  test('the player, PiP and the mini player follow the warning', () {
    // A warning built again (chat only, then the video back) does not let
    // a covered stream go while it reads its labels again.
    expect(
      code,
      contains(
        '_contentGate=followContentGate(_contentGate,gate);'
        '_videoStore.setContentGate(_contentGate);',
      ),
    );
    expect(
      code,
      contains(
        'onPipAction:(_){finalvod=_rewoundVod;'
        'vod!=null?vod.togglePlay():pipPlayPause(_videoStore);},',
      ),
    );
    expect(
      code,
      contains(
        'void_minimizeToMiniPlayer(){if(!_contentGate.allowsLeaving)return;',
      ),
    );
    // A fallback engine starts where the warning stands.
    expect(code, contains('..setContentGate(_contentGate);'));
  });

  test('live rewind: IVS only, one video slot, the live kept safe', () {
    expect(
      code,
      contains('if(storeisIvsVideoStore)_rewind=_buildRewind(store);'),
    );
    expect(code, contains('finalrewind?=>LiveRewindVideo(key:_videoKey,'));
    expect(code, contains('rewind:_rewind,'));
    expect(
      code,
      contains('Provider<LiveRewindStore?>.value(value:_rewind,child:Stack('),
    );
    expect(code, contains('createReplay:_buildReplay,'));
    expect(code, contains('assetsStore:chat.assetsStore,'));
    expect(code, contains('ownsAssets:false,'));
    expect(code, contains('boolget_canSwitchToBroadcast=>!_rewinding&&'));
    expect(
      code,
      contains('if(storeis!IvsVideoStore)returnfalse;_rewind?.dropToLive();'),
    );
    expect(code, contains('_rewind?.dispose();_rewind=null;store.dispose();'));
    expect(code, contains('_rewind?.dispose();if(!_handedOff){'));
    expect(
      code,
      contains(
        'if(!store.paused)store.handlePausePlay();'
        'rewind?.dropToLive(resume:false);',
      ),
    );
    expect(code, contains('finalrewind=_rewind?..covered=true;'));
    expect(code, contains('_rewind?.covered=false;'));
    expect(
      code,
      contains(
        'if(_rewoundVodcasefinalIvsVodStorevod){'
        'unawaited(vod.handleAppBackground());',
      ),
    );
    expect(
      code,
      contains(
        '..onSettled=(){'
        'if(mounted&&WidgetsBinding.instance.lifecycleState=='
        'AppLifecycleState.paused){_backgroundFrontPlayer();}};',
      ),
    );
    expect(count('_backgroundFrontPlayer();'), 2);
    expect(
      code,
      contains(
        'DateTime.tryParse(_videoStore.streamInfo?.startedAt??\'\')??'
        'clock.now(),',
      ),
    );
    expect(
      code,
      contains(
        '(settingsStore.showLatency&&_videoStore.streamInfo!=null||'
        'rewound!=null)&&',
      ),
    );
  });

  test('the video stats are drawn in every layout', () {
    expect(count('Positioned.fill(child:statsLayer)'), 1);
    expect(count('children:[chrome,statsLayer,]'), 2);
  });

  test("a tablet's panels know where the video is", () {
    // The picture itself, in every layout and in PiP, reports its place.
    expect(
      code,
      contains('finalplayer=PanelAvoidTarget(holder:_panelAvoid,child:'),
    );
    // Over every layout, so the user card, the points and the emote menu
    // keep it clear.
    expect(
      code,
      contains(
        'Positioned.fill(child:PanelAvoidScope(holder:_panelAvoid,'
        'child:ChannelKeyboardScope(child:videoChat),),)',
      ),
    );
  });

  test("the overlays learn of the keyboard above the Scaffold's body", () {
    final code = _code(
      File('lib/screens/channel/channel.dart').readAsStringSync(),
    );
    // The Scaffold removes the keyboard's inset from its body: the scope
    // wraps the whole screen, Scaffold included.
    expect(code, contains('ChannelKeyboardScope(child:videoChat)'));
    expect(code, contains('finalvideoChat=Observer('));
  });

  test("the double tap's side column is full screen beside the chat", () {
    // The double tap (and its screen-reader action) goes through the cycle,
    // which knows which side column it opened.
    expect(
      code,
      contains(
        'void_cycleLandscapeChatMode(){HapticFeedback.lightImpact();'
        '_chatCycle.next();'
        'announce(context,_chatCycle.current.label(context.l10n));}',
      ),
    );
    expect(count('_cycleLandscapeChatMode'), 3);
    // Read where the layout's Observer tracks it.
    expect(code, contains('finalplainSide=_chatCycle.plainSide;'));
    // A tablet's video column drops its info area there, on either side of
    // the chat, and keeps the same player (the column is the same widget).
    expect(count('_buildTabletVideoColumn(video,infoArea:!plainSide,)'), 2);
    expect(count('_buildTabletVideoColumn('), 3);
    // The tablet's chat column is the same in both.
    expect(
      code,
      contains('child:tablet?_buildTabletChat(chat,settingsStore,):chat,'),
    );
    // Portrait ends it; leaving the screen stops it.
    expect(code, contains('if(context.isPortrait)_chatCycle.reset();'));
    expect(code, contains('_chatCycle.dispose();'));
  });

  test('a live that comes back under the replay the app opened is offered, '
      'never forced', () {
    expect(
      code,
      contains('_latestBroadcast=null);_offerLiveOverReplay();return;'),
    );
    expect(code, contains('whenComplete(()=>_replayOpened=false)'));
    expect(code, contains('if(!_replayOpened||route==null||!mounted)return;'));
    expect(code, contains('popUntil((other)=>other==route)'));
  });

  test('opening a sheet never rebuilds the whole screen', () {
    expect(count('ModalRoute.of('), 1);
    expect(
      code,
      contains('Builder(builder:(context){_route=ModalRoute.of(context);'),
    );
  });

  test('the PiP swipe redraws only the video, never the whole screen', () {
    final start = code.indexOf('void_handlePipDragStart(');
    final end = code.indexOf('void_scheduleSystemUiModeSync(');
    expect(start, greaterThan(0));
    expect(end, greaterThan(start));
    expect(code.substring(start, end), isNot(contains('setState(')));
    expect(code, contains('animation:_pipDrag,'));
  });

  test('the PiP swipe leaves the status bar and quick brushes alone', () {
    expect(code, contains('onPanDown:_handlePipDragDown,'));
    expect(code, contains('if(_pipDragFromEdge||_videoStore.isInPipMode||'));
    expect(
      code,
      contains(
        'if(pipDragCommits(distance:_pipDragDistance,'
        'velocity:details.velocity.pixelsPerSecond.dy,)){',
      ),
    );
  });

  test('landscape swipes: over the video only, under the setting, switching '
      'like the drawer', () {
    expect(count('PlayerSwipeLayer('), 1);
    expect(
      code,
      contains(
        'finalswipes=context.isLandscape?Observer(builder:(context)=>'
        'settingsStore.landscapeSwipes&&'
        '!settingsStore.landscapeForceVerticalChat?PlayerSwipeLayer(',
      ),
    );
    expect(
      code,
      contains('Navigator.of(context,).pushReplacement(streamRoute(stream)),'),
    );
    expect(
      _code(
        File(
          'lib/screens/channel/followed_channels_drawer.dart',
        ).readAsStringSync(),
      ),
      contains('navigator.pushReplacement(streamRoute(stream));'),
    );
  });

  test('the brightness goes back in portrait, in PiP and on leaving', () {
    expect(
      code,
      contains('if(context.isPortrait){_levels.releaseBrightness();}'),
    );
    expect(
      code,
      contains('_eventsStore.clearCelebration();_levels.releaseBrightness();'),
    );
    expect(code, contains('_levels.dispose();'));
  });

  test('the overlay chat is built in full screen only', () {
    expect(
      code,
      contains('if(settingsStore.showVideo&&settingsStore.fullScreen){'),
    );
    expect(
      code,
      contains(
        'builder:(_)=>OverlayChatFrame(width:width,placement:placement,'
        'showHandles:_videoStore.overlayVisible,',
      ),
    );
  });

  test('the bar height is read under the top overlay only', () {
    expect(code, contains('Observer(builder:(_)=>ChannelChatTopOverlay('));
  });

  test('creator goals follow the community highlights setting', () {
    expect(
      code,
      contains(
        'goals:settingsStore.showCommunityHighlights'
        '?()=>_eventsStore.bannerGoals:null,',
      ),
    );
    expect(
      code,
      contains(
        'void_showGoalReached(CreatorGoalgoal){if(!mounted||'
        '!context.settingsStore.showCommunityHighlights)return;',
      ),
    );
  });

  test('the resub prompt is no longer in the top stack', () {
    expect(code, isNot(contains('resubShare')));
  });

  test('the resub prompt sits right above the chat input', () {
    expect(
      _code(
        File(
          'lib/screens/channel/chat/widgets/chat_bottom_bar.dart',
        ).readAsStringSync(),
      ),
      contains(
        'finalbottomBarContent=Column(children:['
        'ResubShareBanner(chatStore:chatStore),',
      ),
    );
  });

  test(
    'back keeps a live stream in the mini player when the setting is on',
    () {
      expect(code, contains('onBack:_leaveFromBack,'));
      expect(code, contains('VideoOverlay(onBack:_leaveFromBack,'));
      expect(
        code,
        contains(
          'if(!settingsStore.showOverlay)PopScope(canPop:Platform.isIOS,'
          'onPopInvokedWithResult:(didPop,_){if(!didPop)_leaveFromBack();},',
        ),
      );
      final start = code.indexOf('void_leaveFromBack(');
      expect(start, greaterThan(0));
      expect(
        code.substring(start),
        startsWith(
          'void_leaveFromBack(){finalsettings=context.settingsStore;'
          'if(settings.miniPlayerOnBack&&settings.showVideo&&!_playbackPaused&&'
          '_videoStore.streamInfo!=null){_handOffToMiniPlayer();}'
          'Navigator.of(context).pop();}',
        ),
      );
    },
  );
}
