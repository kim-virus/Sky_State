"""Fetch the pinned ML Kit translation resource bundle (not language models).

Works on Windows or macOS. The generated directory is excluded from submission.
Uses the plugin maintainer's SwiftPM 9.0.3 release and its published SHA-256.
"""
from io import BytesIO
from pathlib import Path, PurePosixPath
import hashlib
import stat
import urllib.request
import zipfile

ROOT = Path(__file__).resolve().parents[1]
VERSION = '9.0.3'
BUNDLE = 'MLKitTranslate_resource.bundle'
SHA256 = 'c64df63204a0cfa31c85efa8329ec1241b06849cfe47b03039e4868fecd25e47'
URL = f'https://github.com/d-date/google-mlkit-swiftpm/releases/download/{VERSION}/{BUNDLE}.zip'


def install_bundle(data, destination):
    if hashlib.sha256(data).hexdigest() != SHA256:
        raise ValueError('Resource checksum mismatch; nothing installed')
    with zipfile.ZipFile(BytesIO(data)) as archive:
        files = archive.infolist()
        if not files or sum(f.file_size for f in files) > 10 * 1024 * 1024:
            raise ValueError('Unexpected resource archive size')
        for f in files:
            path = PurePosixPath(f.filename)
            if (path.is_absolute() or '..' in path.parts or '\\' in f.filename
                    or ':' in f.filename or not path.parts or path.parts[0] != BUNDLE
                    or stat.S_ISLNK(f.external_attr >> 16)):
                raise ValueError('Unexpected resource archive path')
        for f in files:
            path = destination.joinpath(*PurePosixPath(f.filename).parts)
            if not path.resolve().is_relative_to(destination.resolve()):
                raise ValueError('Resource destination escaped')
            if f.is_dir():
                path.mkdir(parents=True, exist_ok=True)
            else:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_bytes(archive.read(f))


def main():
    request = urllib.request.Request(URL, headers={'User-Agent': 'Sky-State-iOS-setup'})
    with urllib.request.urlopen(request, timeout=30) as response:
        data = response.read(2 * 1024 * 1024 + 1)
    if len(data) > 2 * 1024 * 1024:
        raise ValueError('Unexpected download size')
    install_bundle(data, ROOT / 'app/ios/mlkit_bundles')
    print(f'ML Kit {VERSION} translation resource ready; SHA-256 verified. Language models download inside the app.')


if __name__ == '__main__':
    try:
        main()
    except Exception as error:
        raise SystemExit(f'iOS resource preparation failed ({type(error).__name__}); build must wait until this succeeds.')
