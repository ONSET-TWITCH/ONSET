import 'package:mobx/mobx.dart' show Observable, runInAction;
import 'package:mocktail/mocktail.dart';
import 'package:onset/apis/twitch_vod_service.dart';
import 'package:onset/screens/channel/video/stores/live_rewind_store.dart';
import 'package:onset/screens/vod/vod_player_controller.dart';

class MockRewindVodService extends Mock implements TwitchVodService {}

class FakeRewindLive implements RewindableLive {
  final _streamId = Observable<String?>('319796132854');
  final _paused = Observable(false);
  final _latencyMs = Observable<int?>(3000);
  final calls = <String>[];

  @override
  String get userLogin => 'streamer';

  @override
  String? get streamId => _streamId.value;
  set streamId(String? value) => runInAction(() => _streamId.value = value);

  @override
  bool get paused => _paused.value;
  set paused(bool value) => runInAction(() => _paused.value = value);

  @override
  int? get latencyMs => _latencyMs.value;
  set latencyMs(int? value) => runInAction(() => _latencyMs.value = value);

  @override
  String streamQuality = '720p60';

  @override
  bool muted = false;

  @override
  double volume = 1;

  @override
  void setFocusSuppressed(bool suppressed, {bool stillWatching = false}) =>
      calls.add('suppress:$suppressed${stillWatching ? ':watching' : ''}');

  @override
  void handlePausePlay() {
    calls.add('pausePlay');
    paused = !paused;
  }

  @override
  void resumeAtLive() => calls.add('resumeAtLive');

  @override
  void setSilenced(bool silenced) => calls.add('silenced:$silenced');

  @override
  void reassertAutoPip() => calls.add('reassertAutoPip');

  @override
  void toggleMute() {
    calls.add('toggleMute');
    muted = !muted;
  }

  @override
  void setVolume(double value) {
    calls.add('volume:$value');
    volume = value;
    muted = false;
  }
}

class FakeRewindVod extends Mock implements VodPlayerController {
  FakeRewindVod(this.startAt) : _position = Observable(startAt);

  final Duration startAt;
  final _status = Observable(VodPlaybackStatus.loading);
  final Observable<Duration> _position;
  final seeks = <Duration>[];
  final picked = <String>[];
  var disposed = false;
  var muteToggles = 0;
  Duration nativeDuration = Duration.zero;

  @override
  VodPlaybackStatus get status => _status.value;
  set status(VodPlaybackStatus value) =>
      runInAction(() => _status.value = value);

  @override
  Duration get position => _position.value;
  set position(Duration value) => runInAction(() => _position.value = value);

  @override
  int get positionSeconds => _position.value.inSeconds;

  @override
  Duration get duration => nativeDuration;

  @override
  bool get paused =>
      status != VodPlaybackStatus.playing &&
      status != VodPlaybackStatus.buffering;

  @override
  void seekTo(Duration target) {
    seeks.add(target);
    position = target;
  }

  @override
  void seekBy(Duration delta) => seekTo(position + delta);

  @override
  void setQuality(String quality) => picked.add(quality);

  @override
  void toggleMute() => muteToggles++;

  @override
  bool get muted => muteToggles.isOdd;

  final _overlayVisible = Observable(true);

  @override
  bool get overlayVisible => _overlayVisible.value;

  @override
  Duration get buffered => position;

  @override
  bool get ended => status == VodPlaybackStatus.ended;

  @override
  double volume = 1;

  @override
  List<String> get qualities => const ['Auto', '720p60'];

  @override
  String get quality => 'Auto';

  @override
  double get playbackRate => 1;

  @override
  void togglePlay() =>
      status = paused ? VodPlaybackStatus.playing : VodPlaybackStatus.paused;

  @override
  void handleVideoTap() =>
      runInAction(() => _overlayVisible.value = !_overlayVisible.value);

  @override
  void showOverlay() => runInAction(() => _overlayVisible.value = true);

  @override
  void dispose() => disposed = true;
}

const rewindLength = Duration(seconds: 1000);
const rewindMediaUrl = 'https://cdn.example/audio_only/index-dvr.m3u8';
const rewindUsherUrl = 'https://usher.ttvnw.net/vod/2961346106.m3u8?sig=s';

void stubEligibleRewind(MockRewindVodService service) {
  when(() => service.getLiveArchive('streamer')).thenAnswer(
    (_) async =>
        const LiveArchive(streamId: '319796132854', vodId: '2961346106'),
  );
  when(
    () => service.getVodUsherUrl(vodId: '2961346106'),
  ).thenAnswer((_) async => rewindUsherUrl);
  when(() => service.openRecordingPlaylist(rewindUsherUrl)).thenAnswer(
    (_) async =>
        const RecordingPlaylist(mediaUrl: rewindMediaUrl, length: rewindLength),
  );
  when(
    () => service.recordingLength(rewindMediaUrl),
  ).thenAnswer((_) async => rewindLength);
}
