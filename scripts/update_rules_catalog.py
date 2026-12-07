"""Keep the server's allowed region IDs aligned with the bundled catalog."""
from pathlib import Path
import json
import re
import sys

root = Path(__file__).resolve().parents[1]
catalog = json.loads((root / 'app/assets/regions_kr.json').read_text(encoding='utf-8-sig'))
aliases = {'geonames-1835847', 'geonames-1838519', 'geonames-1846265'}
ids = sorted({'seoul', 'busan', 'jeju'} | ({item['id'] for item in catalog['regions']} - aliases))
path = root / 'backend/firestore.rules'
before = path.read_text(encoding='utf-8')
after, count = re.subn(
    r'(function allowedRegions\(\) \{\s*return )\[[^;]*\]',
    lambda match: match.group(1) + json.dumps(ids), before,
)
assert count == 1, 'Expected exactly one allowlist function'
after = after.replace(
    'Replaced by the checked-in catalog identifier list during development.',
    'Valid IDs from the bundled region catalog; no arbitrary payloads.',
)
if '--check' in sys.argv:
    assert before == after, 'Rules catalog differs from the app catalog'
else:
    path.write_text(after, encoding='utf-8')
print(f'Rules catalog: {len(ids)} validated region IDs.')
