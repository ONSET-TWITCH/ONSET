import argparse
import pathlib
import sys
import zipfile

CODE = 'lib/arm64-v8a/libapp.so'
MANIFEST = 'assets/flutter_assets/AssetManifest.bin'


def entries(apk):
    return {
        entry.filename: (entry.CRC, entry.file_size)
        for entry in apk.infolist()
        if not entry.filename.startswith('META-INF/')
    }


def reordered(base, patched):
    return sorted(base.read(MANIFEST)) == sorted(patched.read(MANIFEST))


def differences(base, patched):
    old, new = entries(base), entries(patched)
    changed = {
        name
        for name in old.keys() | new.keys()
        if name != CODE and old.get(name) != new.get(name)
    }
    if changed == {MANIFEST} and MANIFEST in old and MANIFEST in new:
        if reordered(base, patched):
            return []
    return sorted(changed)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('base', type=pathlib.Path)
    parser.add_argument('patched', type=pathlib.Path)
    parser.add_argument('jar', type=pathlib.Path)
    parser.add_argument('--build', type=int, required=True)
    parser.add_argument('--number', type=int, required=True)
    args = parser.parse_args()

    with zipfile.ZipFile(args.base) as base, zipfile.ZipFile(
        args.patched
    ) as patched:
        changed = differences(base, patched)
        if changed:
            print(
                '::error::Only Dart code can be patched; this change needs a '
                'full APK: ' + ', '.join(changed[:20])
            )
            return 1
        if base.read(CODE) == patched.read(CODE):
            print('::error::Nothing changed since the installed build.')
            return 1
        with zipfile.ZipFile(args.jar, 'w', zipfile.ZIP_DEFLATED) as jar:
            jar.writestr(
                f'{args.build}-{args.number}/libapp.so',
                patched.read(CODE),
                compresslevel=9,
            )
    return 0


if __name__ == '__main__':
    sys.exit(main())
