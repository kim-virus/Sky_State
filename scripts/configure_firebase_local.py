"""Import Android Firebase client identifiers into ignored local settings.

Never prints identifiers/keys and never copies service-account credentials.
"""
from pathlib import Path
import json
import sys

root = Path(__file__).resolve().parents[1]
source = Path(sys.argv[1]) if len(sys.argv) > 1 else Path.home() / 'Downloads/google-services.json'
try:
    data = json.loads(source.read_text(encoding='utf-8-sig'))
    assert 'private_key' not in data and data.get('type') != 'service_account'
    clients = [item for item in data['client']
               if item['client_info']['android_client_info']['package_name'] == 'kr.skystate.sky_state']
    assert len(clients) == 1
    client = clients[0]
    values = {
        'FIREBASE_API_KEY': client['api_key'][0]['current_key'],
        'FIREBASE_APP_ID': client['client_info']['mobilesdk_app_id'],
        'FIREBASE_PROJECT_ID': data['project_info']['project_id'],
        'FIREBASE_MESSAGING_SENDER_ID': data['project_info']['project_number'],
    }
    assert all(isinstance(v, str) and v and '\n' not in v and '\r' not in v for v in values.values())
    assert values['FIREBASE_APP_ID'].split(':')[2] == 'android'
    target = root / '.env.local'
    previous = target.read_text(encoding='utf-8-sig') if target.exists() else ''
    lines = [line for line in previous.splitlines() if line.split('=', 1)[0].strip() not in values]
    lines.extend(f'{key}={value}' for key, value in values.items())
    target.write_text('\n'.join(lines) + '\n', encoding='utf-8')
except Exception:
    raise SystemExit('Firebase import failed: verify the Android package and downloaded client configuration. No values printed.')
print('Android package matched. Four Firebase client settings saved locally; no values printed.')
