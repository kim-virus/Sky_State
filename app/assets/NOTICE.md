# Region search data

GeoNames country extract KR.zip, downloaded 2026-11-03.
Source: https://download.geonames.org/export/dump/KR.zip
License: Creative Commons Attribution 4.0 https://creativecommons.org/licenses/by/4.0/
Credit: https://www.geonames.org/

Modified: filtered to ADM1, ADM2 and ADM3 districts ending in -gu; removed the
duplicate Sejong administrative record; combined parent names into searchable
aliases. Missing Korean district names were transliterated (see build_regions.py).
Coordinates are source representative points, not measuring stations or city
averages. No air-quality or weather values are bundled. This snapshot is not an
official administrative register and may lag administrative reorganizations.
Townships, neighborhoods, street addresses and attractions are outside scope.

# Translation attribution

google_translate_attribution.png is the unmodified color-regular@3x.png badge
from Google's official attribution ZIP:
https://docs.cloud.google.com/static/translate/images/google-translate-attribution.zip
Displayed next to ML Kit machine translation results as required by:
https://developers.google.com/ml-kit/language/translation/translation-terms
https://cloud.google.com/translate/attribution
Google marks remain the property of Google; they are not covered by GeoNames' license.
