import AVFoundation
import AmazonIVSPlayer
import Flutter
import UIKit

struct IvsTuning {
  let speedUpCatchUp: Bool
  let rebufferToLive: Bool
  let initialBufferMs: Int64
  let minBufferSec: NSNumber?
  let minBufferCeilingSec: NSNumber?
  let vod: Bool

  init(_ args: [String: Any]?) {
    speedUpCatchUp = args?["speedUpCatchUp"] as? Bool ?? true
    rebufferToLive = args?["rebufferToLive"] as? Bool ?? false
    initialBufferMs = (args?["initialBufferMs"] as? NSNumber)?.int64Value ?? 100
    minBufferSec = args?["llMinBufferSec"] as? NSNumber
    minBufferCeilingSec = args?["llMinBufferCeilingSec"] as? NSNumber
    vod = args?["vod"] as? Bool ?? false
  }

  func makePlayer() -> IVSPlayer {
    vod
      ? IVSPlayer()
      : IvsMakeConfiguredPlayer(speedUpCatchUp, minBufferSec, minBufferCeilingSec)
  }

  func apply(to player: IVSPlayer) {
    if vod {
      player.setLiveLowLatencyEnabled(false)
      player.setRebufferToLive(false)
      return
    }
    player.setLiveLowLatencyEnabled(true)
    player.setRebufferToLive(rebufferToLive)
    player.setInitialBufferDuration(CMTime(value: initialBufferMs, timescale: 1000))
  }
}

private func millis(_ time: CMTime) -> Int64? {
  guard time.isValid, time.isNumeric else { return nil }
  let seconds = CMTimeGetSeconds(time)
  guard seconds.isFinite else { return nil }
  return Int64(seconds * 1000)
}

private func orNull(_ value: Any?) -> Any {
  value ?? NSNull()
}

final class IvsPlayerCore: NSObject, IVSPlayer.Delegate {
  let player: IVSPlayer
  private let channel: FlutterMethodChannel
  private let tuning: IvsTuning
  private var ticker: Timer?
  private var disposed = false
  private var pendingStartMs: Int64?
  private var autoPlayPending = false
  private var qualitiesSent = false
  private var sentQualityNames: [String]?
  private var statsEnabled = false
  private var captionsEnabled = false
  private var preferredTrackId: String?
  private var sentTracks: [String]?

  init(channel: FlutterMethodChannel, tuning: IvsTuning) {
    self.channel = channel
    self.tuning = tuning
    player = tuning.makePlayer()
    super.init()
    player.delegate = self
    tuning.apply(to: player)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result) ?? result(FlutterMethodNotImplemented)
    }
    let interval: TimeInterval = tuning.vod ? 0.25 : 1
    let timer = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
      self?.tick()
    }
    RunLoop.main.add(timer, forMode: .common)
    ticker = timer
  }

  func load(_ url: String, startMs: Int64? = nil) {
    guard let source = URL(string: url), !url.isEmpty else { return }
    qualitiesSent = false
    sentQualityNames = nil
    sentTracks = nil
    if tuning.vod {
      pendingStartMs = startMs
      autoPlayPending = true
    }
    player.load(source)
  }

  private func handle(_ call: FlutterMethodCall, _ result: FlutterResult) {
    let args = call.arguments as? [String: Any]
    switch call.method {
    case "play":
      player.play()
      result(nil)
    case "pause":
      player.pause()
      result(nil)
    case "setAutoQuality":
      player.autoQualityMode = true
      result(nil)
    case "setQuality":
      let name = args?["name"] as? String
      if let quality = player.qualities.first(where: { $0.name == name }) {
        player.setQuality(quality, adaptive: true)
      }
      result(nil)
    case "setMuted":
      player.muted = args?["muted"] as? Bool ?? false
      result(nil)
    case "setVolume":
      let volume = (args?["volume"] as? NSNumber)?.floatValue ?? 1
      player.volume = min(max(volume, 0), 1)
      result(nil)
    case "setCaptions":
      captionsEnabled = args?["enabled"] as? Bool ?? false
      applyCaptions()
      sendTextTracks()
      result(nil)
    case "setTextTrack":
      preferredTrackId = args?["id"] as? String
      if let track = player.textTracks.first(where: { $0.trackId == preferredTrackId }) {
        player.textTrack = track
      }
      sendTextTracks()
      result(nil)
    case "setStatsEnabled":
      statsEnabled = args?["enabled"] as? Bool ?? false
      result(nil)
    case "load":
      load(
        args?["url"] as? String ?? "",
        startMs: (args?["startMs"] as? NSNumber)?.int64Value
      )
      result(nil)
    case "seekTo":
      guard tuning.vod else {
        result(FlutterMethodNotImplemented)
        return
      }
      let ms = max((args?["ms"] as? NSNumber)?.int64Value ?? 0, 0)
      if autoPlayPending {
        pendingStartMs = ms
      } else {
        player.seek(to: CMTime(value: ms, timescale: 1000))
      }
      result(nil)
    case "setPlaybackRate":
      let raw = (args?["rate"] as? NSNumber)?.floatValue ?? 1
      let rate = raw.isNaN ? 1 : raw
      player.playbackRate = tuning.vod ? min(max(rate, 0.5), 2) : min(max(rate, 1), 1.1)
      result(nil)
    case "getPosition":
      guard tuning.vod else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(millis(player.position))
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func applyCaptions() {
    guard captionsEnabled else { return }
    if let preferred = player.textTracks.first(where: { $0.trackId == preferredTrackId }) {
      if player.textTrack?.trackId != preferred.trackId {
        player.textTrack = preferred
      }
    } else if player.textTrack == nil, let first = player.textTracks.first {
      player.textTrack = first
    }
  }

  private func sendTextTracks() {
    let list = player.textTracks.map {
      ["id": $0.trackId, "label": $0.label, "language": $0.languageTag]
    }
    let selected = player.textTrack?.trackId
    let signature = list.map { $0["id"] ?? "" } + [selected ?? ""]
    if signature == sentTracks { return }
    sentTracks = signature
    send(["type": "textTracks", "list": list, "selected": orNull(selected)])
  }

  private func stateName(_ state: IVSPlayer.State) -> String {
    switch state {
    case .idle: return "IDLE"
    case .ready: return "READY"
    case .buffering: return "BUFFERING"
    case .playing: return "PLAYING"
    case .ended: return "ENDED"
    @unknown default: return "IDLE"
    }
  }

  private func sortedQualityNames() -> [String] {
    Array(player.qualities)
      .sorted {
        if $0.height != $1.height { return $0.height > $1.height }
        if $0.framerate != $1.framerate { return $0.framerate > $1.framerate }
        return $0.bitrate > $1.bitrate
      }
      .map { $0.name }
  }

  func player(_ player: IVSPlayer, didChangeState state: IVSPlayer.State) {
    send(["type": "state", "state": stateName(state)])
    if state == .ready {
      if !tuning.vod {
        player.play()
      } else if autoPlayPending {
        autoPlayPending = false
        if let start = pendingStartMs {
          player.seek(to: CMTime(value: max(start, 0), timescale: 1000))
        }
        pendingStartMs = nil
        player.play()
      }
    }
    if state == .playing {
      applyCaptions()
      sendTextTracks()
      if !qualitiesSent {
        qualitiesSent = true
        let names = sortedQualityNames()
        sentQualityNames = names
        send(["type": "qualities", "list": names])
      }
    }
  }

  func player(_ player: IVSPlayer, didFailWithError error: Error) {
    let nsError = error as NSError
    let result = nsError.userInfo[IVSResultDescriptionErrorKey] as? String
    let message = [nsError.localizedDescription, result].compactMap { $0 }.joined(separator: " | ")
    NSLog("OnsetIVS error code=%ld %@", nsError.code, message)
    send([
      "type": "error",
      "code": nsError.code,
      "msg": message,
      "errorType": NSNull(),
      "source": orNull(nsError.userInfo[IVSSourceDescriptionErrorKey] as? String),
    ])
  }

  func playerWillRebuffer(_ player: IVSPlayer) {
    send(["type": "rebuffering"])
  }

  func player(_ player: IVSPlayer, didChangeQuality quality: IVSQuality?) {
    guard let quality = quality else { return }
    send(["type": "quality", "name": quality.name])
  }

  func player(_ player: IVSPlayer, didOutputCue cue: IVSCue) {
    guard captionsEnabled, let text = cue as? IVSTextCue else { return }
    send([
      "type": "caption",
      "text": text.text,
      "startMs": orNull(millis(text.startTime)),
      "endMs": orNull(millis(text.endTime)),
    ])
  }

  func player(_ player: IVSPlayer, didChangeTextTracks textTracks: [IVSTextTrack]) {
    applyCaptions()
    sendTextTracks()
  }

  func player(_ player: IVSPlayer, didStartAdBreak adBreak: IVSAdBreak) {
    send(["type": "ad", "durationMs": Int64(adBreak.duration * 1000)])
  }

  func player(_ player: IVSPlayer, didChangeDuration duration: CMTime) {
    if tuning.vod {
      send(["type": "duration", "ms": orNull(millis(duration))])
    }
  }

  func player(_ player: IVSPlayer, didSeekTo time: CMTime) {
    if tuning.vod {
      send(["type": "seeked", "ms": orNull(millis(time))])
    }
  }

  private func tick() {
    if disposed { return }
    let position = millis(player.position)
    let ahead = millis(player.buffered)
    if tuning.vod {
      send([
        "type": "progress",
        "positionMs": orNull(position),
        "bufferedMs": orNull(position.flatMap { p in ahead.map { p + $0 } }),
        "durationMs": orNull(millis(player.duration)),
      ])
      return
    }
    send([
      "type": "latency",
      "ms": orNull(millis(player.liveLatency)),
      "bufferMs": orNull(ahead.map { max($0, 0) }),
      "rate": Double(player.playbackRate),
      "lowLatency": player.isLiveLowLatency,
    ])
    if let sent = sentQualityNames {
      let names = sortedQualityNames()
      if !names.isEmpty, names != sent {
        sentQualityNames = names
        send(["type": "qualitiesChanged", "list": names])
      }
    }
    if statsEnabled {
      let quality = player.quality
      send([
        "type": "stats",
        "bitrate": player.videoBitrate,
        "fps": orNull(quality.map { Double($0.framerate) }),
        "dropped": player.videoFramesDropped,
        "decoded": player.videoFramesDecoded,
        "rendered": NSNull(),
        "bufferedMs": orNull(ahead.map { max($0, 0) }),
        "lowLatency": player.isLiveLowLatency,
        "playbackRate": Double(player.playbackRate),
        "bandwidth": player.bandwidthEstimate,
        "quality": orNull(
          quality.map {
            [
              "name": $0.name,
              "width": $0.width,
              "height": $0.height,
              "codecs": $0.codecs,
              "framerate": Double($0.framerate),
              "bitrate": $0.bitrate,
            ] as [String: Any]
          }
        ),
      ])
    }
  }

  private func send(_ data: [String: Any]) {
    if disposed { return }
    channel.invokeMethod("onEvent", arguments: data)
  }

  func dispose() {
    if disposed { return }
    disposed = true
    ticker?.invalidate()
    ticker = nil
    channel.setMethodCallHandler(nil)
    player.delegate = nil
    player.pause()
  }
}

final class IvsPlayerManager {
  private let messenger: FlutterBinaryMessenger
  private let channel: FlutterMethodChannel
  private var players: [Int64: IvsPlayerCore] = [:]
  private var nextId: Int64 = 1

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    channel = FlutterMethodChannel(name: "onset/ivs-texture-manager", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result) ?? result(FlutterMethodNotImplemented)
    }
  }

  func player(_ id: Int64) -> IVSPlayer? {
    players[id]?.player
  }

  private func handle(_ call: FlutterMethodCall, _ result: FlutterResult) {
    let args = call.arguments as? [String: Any]
    switch call.method {
    case "create":
      let id = nextId
      nextId += 1
      let core = IvsPlayerCore(
        channel: FlutterMethodChannel(name: "onset/ivs-texture/\(id)", binaryMessenger: messenger),
        tuning: IvsTuning(args?["config"] as? [String: Any])
      )
      players[id] = core
      core.load(args?["url"] as? String ?? "")
      result(id)
    case "dispose":
      if let id = (args?["textureId"] as? NSNumber)?.int64Value {
        players.removeValue(forKey: id)?.dispose()
      }
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}

final class IvsVideoView: UIView {
  override class var layerClass: AnyClass { IVSPlayerLayer.self }

  init(player: IVSPlayer?) {
    super.init(frame: .zero)
    backgroundColor = .black
    let video = layer as? IVSPlayerLayer
    video?.videoGravity = .resizeAspect
    video?.player = player
  }

  required init?(coder: NSCoder) {
    nil
  }
}

final class IvsPlatformView: NSObject, FlutterPlatformView {
  private let video: IvsVideoView

  init(player: IVSPlayer?) {
    video = IvsVideoView(player: player)
    super.init()
  }

  func view() -> UIView {
    video
  }
}

final class IvsViewFactory: NSObject, FlutterPlatformViewFactory {
  private let manager: IvsPlayerManager

  init(manager: IvsPlayerManager) {
    self.manager = manager
    super.init()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    let id = ((args as? [String: Any])?["id"] as? NSNumber)?.int64Value ?? -1
    return IvsPlatformView(player: manager.player(id))
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }
}
