import 'package:flutter_test/flutter_test.dart';
import 'package:onset/models/onset_release.dart';

Map<String, dynamic> releaseJson({
  Object? tag = 'build-2023',
  Object? body = 'Faster chat\nFix PiP',
  List<Object?>? assets,
}) => {
  'tag_name': tag,
  'body': body,
  'assets':
      assets ??
      [
        {'id': 11, 'name': 'onset-arm64.apk', 'size': 52428800},
        {'id': 12, 'name': 'onset-arm64.apk.sha256', 'size': 64},
      ],
};

void main() {
  group('OnsetRelease.tryParse', () {
    test('reads the build, the notes and both assets', () {
      final release = OnsetRelease.tryParse(releaseJson())!;

      expect(release.build, 2023);
      expect(release.tag, 'build-2023');
      expect(release.notes, 'Faster chat\nFix PiP');
      expect(release.apkAssetId, 11);
      expect(release.shaAssetId, 12);
      expect(release.apkSize, 52428800);
    });

    test('a release without notes reads as empty notes', () {
      expect(OnsetRelease.tryParse(releaseJson(body: null))!.notes, isEmpty);
    });

    test('ignores other assets', () {
      final release = OnsetRelease.tryParse(
        releaseJson(
          assets: [
            {'id': 5, 'name': 'onset-x64.apk', 'size': 1},
            {'id': 11, 'name': 'onset-arm64.apk', 'size': 10},
            {'id': 12, 'name': 'onset-arm64.apk.sha256', 'size': 64},
          ],
        ),
      )!;

      expect(release.apkAssetId, 11);
    });

    test('reads its highest patch', () {
      final release = OnsetRelease.tryParse(
        releaseJson(
          assets: [
            {'id': 21, 'name': 'onset-arm64-patch-2.jar', 'size': 7},
            {'id': 11, 'name': 'onset-arm64.apk', 'size': 10},
            {'id': 30, 'name': 'onset-arm64-patch-10.jar', 'size': 7},
            {'id': 12, 'name': 'onset-arm64.apk.sha256', 'size': 64},
            {'id': 22, 'name': 'onset-arm64-patch-3.jar', 'size': 7},
          ],
        ),
      )!;

      expect(release.patch, (number: 10, assetId: 30));
    });

    test('a release without a well-formed patch has none', () {
      expect(OnsetRelease.tryParse(releaseJson())!.patch, isNull);
      for (final asset in [
        {'id': 21, 'name': 'onset-arm64-patch-0.jar', 'size': 7},
        {'id': 21, 'name': 'onset-arm64-patch-.jar', 'size': 7},
        {'id': 21, 'name': 'onset-arm64-patch-2.jar.part', 'size': 7},
        {'id': 21, 'name': 'onset-arm64-patch-99999999999.jar', 'size': 7},
        {'id': 0, 'name': 'onset-arm64-patch-2.jar', 'size': 7},
        {'id': 'x', 'name': 'onset-arm64-patch-2.jar', 'size': 7},
        {'id': 21, 'name': null, 'size': 7},
      ]) {
        final release = OnsetRelease.tryParse(
          releaseJson(
            assets: [
              asset,
              {'id': 11, 'name': 'onset-arm64.apk', 'size': 10},
              {'id': 12, 'name': 'onset-arm64.apk.sha256', 'size': 64},
            ],
          ),
        )!;
        expect(release.patch, isNull, reason: '$asset');
      }
    });

    for (final tag in [
      'v1.2.3',
      'build-',
      'build-12a',
      'build--3',
      'build-0',
      'prefix-build-12',
      'build-99999999999999999999999',
      12,
      null,
    ]) {
      test('ignores the tag "$tag"', () {
        expect(OnsetRelease.tryParse(releaseJson(tag: tag)), isNull);
      });
    }

    test('needs the APK', () {
      expect(
        OnsetRelease.tryParse(
          releaseJson(
            assets: [
              {'id': 12, 'name': 'onset-arm64.apk.sha256', 'size': 64},
            ],
          ),
        ),
        isNull,
      );
    });

    test('needs the hash, nothing is installed unverified', () {
      expect(
        OnsetRelease.tryParse(
          releaseJson(
            assets: [
              {'id': 11, 'name': 'onset-arm64.apk', 'size': 10},
            ],
          ),
        ),
        isNull,
      );
    });

    test('rejects negative or missing ids and sizes', () {
      for (final apk in [
        {'id': -1, 'name': 'onset-arm64.apk', 'size': 10},
        {'id': 11, 'name': 'onset-arm64.apk', 'size': -10},
        {'name': 'onset-arm64.apk', 'size': 10},
        {'id': '11', 'name': 'onset-arm64.apk', 'size': 10},
      ]) {
        expect(
          OnsetRelease.tryParse(
            releaseJson(
              assets: [
                apk,
                {'id': 12, 'name': 'onset-arm64.apk.sha256', 'size': 64},
              ],
            ),
          ),
          isNull,
          reason: '$apk',
        );
      }
    });

    test('rejects what is not a release', () {
      expect(OnsetRelease.tryParse(null), isNull);
      expect(OnsetRelease.tryParse('build-3'), isNull);
      expect(OnsetRelease.tryParse(releaseJson()..['assets'] = 'x'), isNull);
      expect(
        OnsetRelease.tryParse(releaseJson(assets: ['onset-arm64.apk', null])),
        isNull,
      );
    });
  });
}
