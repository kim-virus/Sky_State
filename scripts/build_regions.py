"""Build the bundled KR administrative-place index from a GeoNames KR.zip.

Usage: python scripts/build_regions.py path/to/KR.zip
No API credentials or air-quality values are present in this dataset.
"""
import hashlib
import json
from pathlib import Path
import re
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
# Korean display labels missing from GeoNames alternate names, transliterated
# from the supplied romanized district names. Coordinates remain unmodified.
LABELS = dict(zip(
    ['Buk-gu', 'Nam-gu', 'Deokjin-gu', 'Wansan-gu', 'Suji-gu', 'Cheoin-gu',
     'Deogyang-gu', 'Danwon-gu', 'Sangnok-gu', 'Dongan-gu', 'Manan-gu',
     'Jungwon-gu', 'Sujeong-gu', 'Yeongtong-gu', 'Paldal-gu', 'Gwonseon-gu', 'Jangan-gu'],
    ['북구', '남구', '덕진구', '완산구', '수지구', '처인구', '덕양구', '단원구',
     '상록구', '동안구', '만안구', '중원구', '수정구', '영통구', '팔달구', '권선구', '장안구']))

def korean_names(row):
    return [x for x in row[3].split(',') if re.fullmatch('[가-힣 ]+', x)]

def label(row):
    names = korean_names(row)
    if row[7] == 'ADM1':
        return min(names, key=len)
    endings = [x for x in names if x.endswith(('시', '군', '구'))]
    if endings:
        return min(endings, key=len)
    if names:
        return min(names, key=len) + {'gu': '구', 'gun': '군', 'si': '시'}[row[1].split('-')[-1].lower()]
    return LABELS[row[1]]

def aliases(row):
    return list(dict.fromkeys([label(row), row[1], row[2], *korean_names(row),
                              re.sub(r'-(si|gun|gu)$', '', row[2], flags=re.I)]))

def main():
    archive = Path(sys.argv[1])
    with zipfile.ZipFile(archive) as z:
        rows = [line.split('\t') for line in z.read('KR.txt').decode('utf-8').splitlines()]
    provinces = {r[10]: r for r in rows if r[7] == 'ADM1'}
    counties = {(r[10], r[11]): r for r in rows if r[7] == 'ADM2'}
    selected = [r for r in rows if r[7] in ('ADM1', 'ADM2') or
                (r[7] == 'ADM3' and r[1].endswith('-gu'))]
    # Sejong has the same city represented at two administrative levels.
    selected = [r for r in selected if r[0] != '8659242']
    regions = []
    for row in selected:
        parents = []
        if row[7] != 'ADM1':
            parents.append(provinces[row[10]])
        if row[7] == 'ADM3':
            parents.append(counties[(row[10], row[11])])
        names = [label(p) for p in parents] + [label(row)]
        variants = aliases(row)
        for parent in reversed(parents):
            variants = list(dict.fromkeys(variants + [a + ' ' + v for a in aliases(parent) for v in variants]))
        regions.append(dict(id='geonames-' + row[0], name=' '.join(names),
                            englishName=' '.join(p[2] for p in parents + [row]),
                            latitude=float(row[4]), longitude=float(row[5]),
                            aliases=variants, featureCode=row[7]))
    regions.sort(key=lambda r: r['name'])
    result = dict(source='GeoNames', sourceUrl='https://download.geonames.org/export/dump/KR.zip',
                  license='CC BY 4.0', retrievedAt='2026-11-03',
                  sourceSha256=hashlib.sha256(archive.read_bytes()).hexdigest(), regions=regions)
    dest = ROOT / 'app/assets/regions_kr.json'
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print(f'Wrote {len(regions)} administrative places; no concentration data.')

if __name__ == '__main__':
    main()
