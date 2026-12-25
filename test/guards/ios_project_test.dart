import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  String read(String path) =>
      File(path).readAsStringSync().replaceAll('\r\n', '\n');

  test('every pod is built for iOS 15, the oldest Xcode 27 accepts', () {
    final podfile = read('ios/Podfile');

    expect(
      podfile,
      matches(RegExp(r"^platform :ios, '15\.0'", multiLine: true)),
    );
    expect(
      podfile.substring(podfile.indexOf('post_install')),
      contains("build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'"),
    );
    expect(
      RegExp(r'IPHONEOS_DEPLOYMENT_TARGET = ([\d.]+);')
          .allMatches(read('ios/Runner.xcodeproj/project.pbxproj'))
          .map((match) => match[1])
          .toSet(),
      {'15.0'},
    );
  });

  test('the app starts with a scene, which the iOS 27 SDK requires', () {
    final plist = read('ios/Runner/Info.plist');
    expect(plist, contains('<key>UIApplicationSceneManifest</key>'));
    expect(plist, contains('<string>FlutterSceneDelegate</string>'));
    expect(
      plist,
      matches(
        RegExp(r'<key>UISceneStoryboardFile</key>\s*<string>Main</string>'),
      ),
    );

    final delegate = read('ios/Runner/AppDelegate.swift');
    expect(
      delegate,
      contains(
        'class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate',
      ),
    );
    final engineReady = delegate.indexOf('didInitializeImplicitFlutterEngine');
    expect(engineReady, isNonNegative);
    for (final registration in [
      'GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)',
      'IvsPlayerManager(messenger:',
      'withId: "onset/ivs-view"',
    ]) {
      expect(delegate.indexOf(registration), greaterThan(engineReady));
    }
  });

  test('every native file is part of the Xcode project', () {
    final project = read('ios/Runner.xcodeproj/project.pbxproj');
    final files = Directory('ios/Runner')
        .listSync()
        .map((file) => file.uri.pathSegments.last)
        .where((name) => name.endsWith('.swift') || name.endsWith('.m'));

    expect(files, containsAll(['AppDelegate.swift', 'IvsPlayer.swift']));
    for (final name in files) {
      expect(project, contains('/* $name in Sources */,'), reason: name);
    }
  });

  test('iPhone reads every player setting Android reads', () {
    Set<String> keys(String path, RegExp pattern) =>
        pattern.allMatches(read(path)).map((match) => match[1]!).toSet();

    final android = keys(
      'android/app/src/main/kotlin/app/onset/IvsTuning.kt',
      RegExp(r'args\["(\w+)"\]'),
    );
    final iphone = keys(
      'ios/Runner/IvsPlayer.swift',
      RegExp(r'args\?\["(\w+)"\]'),
    );

    expect(android, containsAll(['llMinBufferSec', 'speedUpCatchUp', 'vod']));
    expect(iphone, containsAll(android));
  });

  test('app_links alone opens links, and tapped notifications reach the '
      'app', () {
    expect(
      read('ios/Runner/Info.plist'),
      matches(RegExp(r'<key>FlutterDeepLinkingEnabled</key>\s*<false/>')),
    );
    final delegate = read('ios/Runner/AppDelegate.swift');
    final set = delegate.indexOf(
      'UNUserNotificationCenter.current().delegate = self',
    );
    expect(set, isNonNegative);
    expect(set, lessThan(delegate.indexOf('return super.application(')));
  });
}
