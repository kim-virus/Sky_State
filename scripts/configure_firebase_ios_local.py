"""Import a Firebase Apple CLIENT plist; never print or copy credentials.

Writes ignored .env.ios.local and leaves Android .env.local unchanged.
Usage: python scripts/configure_firebase_ios_local.py /path/GoogleService-Info.plist
"""
from pathlib import Path
import plistlib
import sys

BUNDLE_ID = 'kr.skystate.skyState'
ROOT = Path(__file__).resolve().parents[1]


def read_settings(path):
    if not path.exists():
        return {}
    return dict(line.split('=', 1) for line in
                path.read_text(encoding='utf-8-sig').splitlines()
                if '=' in line and not line.lstrip().startswith('#'))


def import_settings(source, root=ROOT):
    data = plistlib.loads(source.read_bytes())
    if not isinstance(data, dict) or 'private_key' in data:
        raise ValueError('Client plist required')
    if data.get('BUNDLE_ID') != BUNDLE_ID:
        raise ValueError('Bundle ID mismatch')
    fields = {
        'FIREBASE_IOS_API_KEY': 'API_KEY',
        'FIREBASE_IOS_APP_ID': 'GOOGLE_APP_ID',
        'FIREBASE_IOS_BUNDLE_ID': 'BUNDLE_ID',
        'FIREBASE_PROJECT_ID': 'PROJECT_ID',
        'FIREBASE_MESSAGING_SENDER_ID': 'GCM_SENDER_ID',
    }
    values = {key: data.get(field) for key, field in fields.items()}
    if not all(isinstance(v, str) and v and '\n' not in v and '\r' not in v
               and 'REPLACE' not in v for v in values.values()):
        raise ValueError('Incomplete client plist')
    app_id = values['FIREBASE_IOS_APP_ID'].split(':')
    if (len(app_id) != 4 or app_id[0] != '1' or app_id[2] != 'ios'
            or app_id[1] != values['FIREBASE_MESSAGING_SENDER_ID'] or not app_id[3]):
        raise ValueError('Not an iOS app registration')
    target = root / '.env.ios.local'
    android = read_settings(root / '.env.local')
    current = read_settings(target)
    for existing in (android, current):
        for key in ('FIREBASE_PROJECT_ID', 'FIREBASE_MESSAGING_SENDER_ID'):
            previous = existing.get(key, '')
            if previous and 'REPLACE' not in previous and previous != values[key]:
                raise ValueError('Choose the same Firebase project as Android')
    endpoints = {key: current.get(key) or android.get(key) or placeholder
                 for key, placeholder in {
                     'API_BASE_URL': 'REPLACE_WITH_PUBLIC_HTTPS_AIR_QUALITY_ENDPOINT',
                     'WEATHER_API_BASE_URL': 'REPLACE_WITH_PUBLIC_HTTPS_WEATHER_ENDPOINT',
                 }.items()}
    text = '\n'.join(f'{k}={v}' for k, v in {**endpoints, **values}.items()) + '\n'
    # Restrict permissions when running on macOS/Linux; existing Windows ACLs apply.
    with target.open('w', encoding='utf-8', newline='\n') as output:
        target.chmod(0o600)
        output.write(text)


if __name__ == '__main__':
    source = Path(sys.argv[1]) if len(sys.argv) == 2 else Path.home() / 'Downloads/GoogleService-Info.plist'
    try:
        import_settings(source)
    except Exception:
        raise SystemExit('iOS import failed. Verify the client plist, bundle ID and matching Firebase project. No values printed.')
    print('iOS client settings saved in .env.ios.local. Android settings preserved. No values printed.')
