import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory folder;

  setUp(() => folder = Directory.systemTemp.createTempSync('make_patch'));
  tearDown(() => folder.deleteSync(recursive: true));

  const code = 'lib/arm64-v8a/libapp.so';
  const manifest = 'assets/flutter_assets/AssetManifest.bin';
  const base = {
    code: 'old code',
    'classes.dex': 'kotlin',
    manifest: 'logo@2x logo@3x',
    'assets/flutter_assets/assets/release-notes.md': 'notes',
    'META-INF/CERT.SF': 'signature',
  };

  ProcessResult run(Map<String, String> patched) {
    void write(String name, Map<String, String> files) {
      final result = Process.runSync('python3', [
        '-c',
        'import json, sys, zipfile\n'
            'with zipfile.ZipFile(sys.argv[1], "w") as apk:\n'
            '  for name, text in json.loads(sys.argv[2]).items():\n'
            '    apk.writestr(name, text)',
        '${folder.path}/$name',
        jsonEncode(files),
      ]);
      expect(result.exitCode, 0, reason: '${result.stderr}');
    }

    write('base.apk', base);
    write('patched.apk', patched);
    return Process.runSync('python3', [
      'tool/patch/make_patch.py',
      '${folder.path}/base.apk',
      '${folder.path}/patched.apk',
      '${folder.path}/patch.jar',
      '--build=2075',
      '--number=77',
    ]);
  }

  test('new Dart code alone makes a patch named after its build', () {
    final result = run({
      ...base,
      code: 'new code',
      'META-INF/CERT.SF': 'another signature',
    });

    expect(result.exitCode, 0, reason: '${result.stdout}${result.stderr}');
    final content = Process.runSync('python3', [
      '-c',
      'import json, sys, zipfile\n'
          'jar = zipfile.ZipFile(sys.argv[1])\n'
          'print(json.dumps({n: jar.read(n).decode() for n in jar.namelist()}))',
      '${folder.path}/patch.jar',
    ]);
    expect(jsonDecode('${content.stdout}'), {'2075-77/libapp.so': 'new code'});
  });

  for (final (what, change) in [
    ('Kotlin code', {'classes.dex': 'new kotlin'}),
    ('an asset', {'assets/flutter_assets/assets/release-notes.md': 'new'}),
    ('the asset list', {manifest: 'logo@2x icon@3x'}),
    ('a new library', {'lib/arm64-v8a/libnew.so': 'native'}),
  ]) {
    test('refuses a change to $what', () {
      final result = run({...base, code: 'new code', ...change});

      expect(result.exitCode, 1);
      expect('${result.stdout}', contains(change.keys.single));
      expect(File('${folder.path}/patch.jar').existsSync(), isFalse);
    });
  }

  test('the asset list in another order is not a change', () {
    final result = run({
      ...base,
      code: 'new code',
      manifest: 'logo@3x logo@2x',
    });

    expect(result.exitCode, 0, reason: '${result.stdout}');
    expect(File('${folder.path}/patch.jar').existsSync(), isTrue);
  });

  test('refuses another order along with a changed file', () {
    final result = run({
      ...base,
      code: 'new code',
      manifest: 'logo@3x logo@2x',
      'classes.dex': 'new kotlin',
    });

    expect(result.exitCode, 1);
    expect('${result.stdout}', contains('classes.dex'));
  });

  test('refuses a removed file', () {
    final result = run({...base, code: 'new code'}..remove('classes.dex'));
    expect(result.exitCode, 1);
  });

  test('refuses a patch that changes nothing', () {
    expect(run({...base}).exitCode, 1);
  });
}
