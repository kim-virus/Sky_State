# Sky State · 1단계

Flutter/Dart로 작성한 Android용 지역별 대기 정보 앱이다. 서울·부산·제주를 앱 시작 시 조회하고 지역 선택 시 상세 대기 정보를 표시한다.

실제 Open-Meteo Air Quality API의 현재 CAMS 모델 자료를 사용하며, **모델 추정값이며 관측값이 아님**을 표시한다.

2026-11-18 평가 기준에 맞춰 **Flutter 3.47.5 stable / Dart 3.13.4**로 의존성·분석·시험·Android 빌드와 실행을 확인한 제출본이다.

## 화면 구성

아래 파일 경로는 `app/` 폴더를 기준으로 한다.

| 화면·구성 요소 | 파일 | 하는 일 |
| --- | --- | --- |
| 초기 화면 | `lib/presentation/home_screen.dart` | 서울·부산·제주 기본 목록을 표시하고, 앱 시작 시 실제 API에서 대기 정보를 조회한다. 지역을 선택하면 상세 화면으로 이동한다. |
| 상세 화면 | `lib/presentation/detail_screen.dart` | 선택한 지역의 PM10·PM2.5 농도, 단위, 등급, 데이터 기준 시각, 출처와 모델 자료 안내를 표시한다. |
| 공통 표시 요소 | `lib/presentation/air_quality_widgets.dart` | 대기 정보 카드, 등급 표시, 로딩·실패 안내 등 공통 요소를 구성한다. |
| 조회 상태 관리 | `lib/presentation/air_quality_controller.dart` | 지역별 조회 상태를 관리하고 API 요청 결과를 화면에 전달한다. |

화면 이동: **초기 화면 → 지역 선택 → 상세 화면 → 뒤로가기 → 초기 화면**

UI 설계서의 청색 계열 배경, 흰색 카드, 청색 버튼 스타일을 반영했다. 대기 등급은 색상과 텍스트를 함께 표시한다.

언어 선택·동기화 시작 화면은 건너뛰고 초기 화면으로 진입한다. 검색·날씨·즐겨찾기·번역 등 이번 범위에 포함되지 않는 기능의 버튼은 표시하지 않는다.

## 더미 데이터

앱 실행 화면에는 **더미 미세먼지 데이터를 사용하지 않는다.** 실제 Open-Meteo 대기질 API에서 현재 시점의 CAMS 모델 자료를 조회한다. 모델 추정값이며 측정소 관측값은 아니다.

### 미리 정의한 지역 정보

- 위치: `app/lib/domain/region.dart`
- 구조: `Region { id, name, latitude, longitude }`
- 기본 지역: 서울·부산·제주
- 지역 이름과 대표 좌표만 미리 정의하며, 미세먼지 농도는 저장하거나 하드코딩하지 않는다.

| 지역 | ID | 위도 | 경도 |
| --- | --- | --- | --- |
| 서울 | `seoul` | 37.5665 | 126.9780 |
| 부산 | `busan` | 35.1796 | 129.0756 |
| 제주 | `jeju` | 33.4996 | 126.5312 |

### 실제 대기 정보 구조

- 위치: `app/lib/domain/air_quality.dart`
- 조회·변환: `app/lib/data/open_meteo_repository.dart`

| 필드 | 의미 |
| --- | --- |
| `pm10` | PM10 농도. 누락 시 `null` |
| `pm25` | PM2.5 농도. 누락 시 `null` |
| `referenceTime` | API가 제공한 데이터 기준 시각 |
| `sourceName` | 데이터 출처 이름 |
| `sourceUrl` | 출처 URL |
| `providerUrl` | 자료 제공기관 URL |
| `licenseUrl` | 라이선스 URL |
| `dataNotice` | 모델 자료의 성격을 설명하는 문구 |

누락값은 0으로 대체하지 않고 ‘자료 없음’으로 표시한다. 실제 숫자 0은 `0.0`으로 표시한다.

자동 시험을 위한 가상 응답은 `app/test/`에서만 사용한다. 시험용 값은 실제 앱 실행 데이터와 분리되어 있다.

## API 선택과 이용 조건

**Open-Meteo Air Quality API**를 선택했다.

인증키가 없고 비상업 교육 과제에 무료로 사용할 수 있으며, 서울·부산·제주를 동일한 좌표 기반 응답 형식으로 조회할 수 있기 때문이다. API 키 발급은 필요 없다. 날씨 API의 `/v1/forecast`와는 다른 서비스다.

- [공식 대기질 문서](https://open-meteo.com/en/docs/air-quality-api): CAMS 전 지구 모델은 약 45km 격자의 모델 자료다. 앱의 지역 이름은 대표 좌표를 의미하며 도시 전체 평균이나 특정 측정소를 의미하지 않는다.
- [공식 이용 조건](https://open-meteo.com/en/terms): 구현 당시 확인한 무료 서비스 조건은 비상업용이며 분당 600, 시간당 5,000, 하루 10,000회 미만 호출이다. 이 앱은 자동 반복 갱신 없이 시작 시 3회, 지역 선택·재시도 시 해당 지역 1회를 요청하고 같은 지역의 진행 중 요청은 중복 실행하지 않는다. 이는 전체 이용자의 사용량을 보장하는 서버 측 제한 장치는 아니다. 배포·광고·유료화·상업 운영 전에는 최신 이용 조건을 다시 확인해야 한다.
- [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/): Open-Meteo와 CAMS·Copernicus 출처 및 라이선스 링크를 앱에 표시한다. 농도 표시 반올림과 등급 변환 사실도 알린다.
- [에어코리아 공공 API](https://www.data.go.kr/data/15073861/openapi.do)도 검토했다. 실시간 측정소 자료를 제공하지만 `serviceKey` 발급이 필요하며, 확인한 자료만으로 모바일 앱에 키를 공개 탑재해도 된다고 단정할 수 없어 직접 연동하지 않았다. 향후 관측 자료로 변경하려면 모바일 공개 사용 허용 여부와 제한 수단을 확인해야 한다. 비밀키가 필요하면 앱에 넣지 않고 과제에서 허용하는 별도 연결 구조를 검토해야 한다.

### 등급과 값 처리

단위는 μg/m³다.

| 오염물질 | 좋음 | 보통 | 나쁨 | 매우 나쁨 |
| --- | --- | --- | --- | --- |
| PM10 | 0–30 | >30–80 | >80–150 | >150 |
| PM2.5 | 0–15 | >15–35 | >35–75 | >75 |

[환경부 출처 등급표를 게시한 국가통계 보도자료](https://www.kostat.go.kr/boardDownload.es?bid=5189&list_no=389983&seq=3) 및 [서울시 대기 정보](https://english.seoul.go.kr/policy/environment-energy-ord/air-quality/air-quality-information/)의 경계값을 적용했다.

소수 농도 구간은 상한값 비교로 빈틈 없이 연결한다. 등급은 **반올림 전 값**으로 계산하고, 화면의 수치만 소수점 첫째 자리로 표시한다. 공식 통합대기환경지수인 CAI, 24시간 평균 또는 공식 미세먼지 예보로 표현하지 않는다.

- PM10과 PM2.5의 등급을 각각 표시한다.
- 상세 화면의 대표 등급은 두 항목 중 더 나쁜 등급이다.
- 하나라도 누락되면 대표 등급은 ‘판단 불가’다.
- `null`·필드 누락은 ‘자료 없음’, 실제 숫자 0은 `0.0`으로 구분한다.
- 음수·문자열·비유한 수·예상과 다른 단위·유효하지 않은 시각은 실패 처리한다.
- 3시간 이상 지난 자료에는 오래된 자료 안내를 표시한다.
- Unix UTC 시각을 해석한 뒤 기기 현지 시각과 UTC 오프셋을 표시한다.

## 설정의 공개 범위와 제한

제출하는 `.env.example`에는 다음 플레이스홀더만 포함한다.

```dotenv
API_BASE_URL=REPLACE_WITH_PUBLIC_HTTPS_AIR_QUALITY_ENDPOINT
```

실제 로컬 설정은 `.env.local`에 별도로 작성하며 Git 및 제출 제외 대상이다. Flutter의 `String.fromEnvironment`와 `--dart-define-from-file`로 설정을 주입한다.

기본 접속 주소를 소스에 하드코딩하거나, 설정이 없을 때 데모 수치로 대체하지 않는다.

**Dart define, `.env` 또는 APK는 비밀 저장소가 아니다.** 빌드에 포함된 값은 추출할 수 있으므로 공개 API 주소만 넣는다. 서버 비밀키·인증 토큰·서비스 계정 정보는 넣지 않는다.

출처·라이선스 문서 링크는 공개 안내 정보로 소스에 포함한다.

- HTTPS 주소만 허용한다.
- 설정 URL의 사용자 정보·쿼리·프래그먼트는 허용하지 않는다.
- HTTP 리다이렉트를 자동으로 따라가지 않는다.
- Android의 평문 HTTP 통신을 차단한다.
- 응답 본문·요청 URL·실제 설정값·예외 원문은 사용자 안내나 앱 로그에 출력하지 않는다.

## 실행 절차

| 구분 | 실제 검증 환경 |
| --- | --- |
| 프레임워크 | Flutter **3.47.5 stable** |
| 언어 | Dart **3.13.4** |
| 빌드 Java | Android Studio JBR 21 |
| 실행 기기 | **SkyState_Assessment_3475** Android 에뮬레이터 |
| Android | 16 / API 36 / x86_64 / 720×1600 / 280dpi |
| 앱 버전 | 1.0.0 |
| 실제 실행 빌드 | x86_64 release APK. 개발용 서명 사용 |

1. [Flutter 공식 아카이브](https://docs.flutter.dev/install/archive)에서 3.47.5 stable Windows SDK를 별도로 준비한다. 포함된 Dart는 3.13.4다. 기존 SDK를 삭제하거나 전역 PATH를 바꿀 필요는 없다.
2. Android SDK와 Java 21을 준비한다. 아래 `flutter` 명령이 지정 SDK를 가리키는지 `flutter --version`으로 확인한다. 여러 SDK가 있으면 해당 SDK의 `bin/flutter.bat` 전체 경로를 사용한다.
3. 이 제출본을 영문 경로에 압축 해제한다. 최상위 `.env.example`을 `.env.local`로 복사하고, `API_BASE_URL`에 공식 문서의 공개 HTTPS 엔드포인트를 입력한다. 기존 로컬 설정은 덮어쓰지 않는다. 접속 쿼리는 앱이 추가한다.
4. Android 에뮬레이터 또는 실기기를 켠다. 아래 `<android-device-id>`를 `flutter devices`에서 확인한 ID로 바꾼다.
5. 프로젝트 최상위에서 실행한다. 실제 설정 파일은 제출하지 않는다.

```powershell
flutter --version
flutter doctor
cd app
flutter pub get
flutter devices
flutter run -d <android-device-id> --dart-define-from-file=../.env.local
```

실제 검증에서는 저장 공간과 빌드 크기를 고려해 아래 x86_64 release APK를 설치했다. `app/`에서 실행한다. ARM 휴대폰에는 해당 대상에 맞는 별도 빌드가 필요하다.

```powershell
flutter analyze
flutter test
flutter build apk --release --target-platform android-x64 --split-per-abi --dart-define-from-file=../.env.local
adb -s <android-device-id> install -r build/app/outputs/flutter-apk/app-x86_64-release.apk
adb -s <android-device-id> shell am start -n kr.skystate.sky_state/.MainActivity
```

검증 기기의 ID는 `emulator-5558`이었다. 다른 기기에서는 실제 ID로 바꾼다. 최소 Android SDK는 24이며 API 24·iOS·ARM 실기기에서 실행했다고 주장하지 않는다. 기존 Windows 환경의 Java 임시 소켓 문제는 실행 세션에서만 `JAVA_TOOL_OPTIONS`를 설정해 처리했다. 오류가 없는 환경에서는 이 추가 설정이 필요 없다.

`pubspec.lock`과 `app/android/gradle/wrapper/gradle-wrapper.properties`를 포함한다. Gradle Wrapper는 9.3.1로 고정되어 있다. 지정 Dart에서 실행할 수 있도록 `pubspec.yaml`의 최소 SDK 조건을 `^3.13.4`로 조정하고 잠금 파일을 다시 해결했다. 앱의 조회·화면 기능 코드는 기존 단계와 같다.

## 확인 방법

### 결과 목록 표시

- 조작: 인터넷에 연결하고 앱을 실행한다. 서울·부산·제주 목록을 스크롤하고 각 지역을 선택한다.
- 기대 결과: 실제 API 응답의 PM10·PM2.5 농도·단위·등급이 목록과 상세에 표시된다. 지역 선택 시 해당 좌표로 조회하며 데이터 기준 시각·출처·모델 안내가 보인다.
- 스크린샷: 01_home.png, 02_regions.png, 03_seoul_detail.png, 05_busan_detail.png, 06_jeju_detail.png

### 하드코딩 금지·플레이스홀더

- 조작: `.env.example`, `app/lib/config/`, `app/lib/data/open_meteo_repository.dart`를 확인하고 다른 지역을 조회한다.
- 기대 결과: 설정 예시에는 플레이스홀더만 있고 실제 접속 설정과 농도는 하드코딩하지 않는다. 지역 이름·좌표는 사전 정의하지만 농도는 API 응답에서 읽는다. 설정 누락이나 실패를 가짜 수치로 대체하지 않는다.
- 스크린샷: 03_seoul_detail.png, 05_busan_detail.png

### README API 선택 이유 등

- 조작: 이 README의 API 선택·이용 조건·설정 공개 범위를 읽고 상세 화면 하단으로 스크롤한다.
- 기대 결과: 키 없는 대기질 API를 선택한 이유, 무료 비상업 사용·출처 조건, 설정의 공개 범위와 제한 방식이 설명되어 있고 앱에도 출처·모델 안내가 보인다.
- 스크린샷: 04_seoul_source.png

### 민감정보 없음

- 조작: 압축 파일의 설정 예시·소스·실행 화면을 확인한다. 실제 `.env.local`, 인증키·비밀번호·서비스 계정 키와 실명·연락처가 포함되었는지 점검한다.
- 기대 결과: 공개 지역 이름·대표 좌표와 실제 API 자료만 사용하며 실제 개인정보·비밀값·로컬 설정 파일이 제출물에 없다. 테스트 데이터는 `app/test/`에 분리되어 있다.
- 스크린샷: 01_home.png, 04_seoul_source.png

### README 실행 절차·확인 방법 절

- 조작: 위 실행 절차대로 지정 SDK로 앱을 실행한다. 확인 방법을 따라 지역을 조회하고, 기기 통신을 차단한 후 재시도한다. 통신을 복원해 다시 조회한다.
- 기대 결과: 두 필수 절에 명령·SDK·기기·조작·기대 결과·캡처가 있고 실행을 재현할 수 있다. 통신 실패는 안내로 처리되며 복구 후 실제 자료를 다시 표시한다.
- 스크린샷: 01_home.png, 07_offline_error.png, 08_recovered.png

시험 데이터: `app/lib/domain/region.dart`의 서울·부산·제주 대표 좌표와 Open-Meteo의 실제 현재 CAMS 자료. 날짜·농도는 조회 시점에 따라 달라지며 캡처 수치를 기대값으로 고정하지 않는다. 등급 경계·null·0 등의 가상 응답은 `app/test/`에서만 사용한다.

네트워크: 실제 API 조회는 온라인에서 확인했다. 실패 시험은 Android 에뮬레이터의 비행기 모드 ON과 Wi-Fi·모바일 데이터 OFF 조건이며 시험 후 기존 통신 상태로 복원했다. 노트북의 네트워크 설정은 바꾸지 않았다.

설정·소스·README 관련 항목은 캡처만으로 판정할 수 없으므로 위에 명시한 파일도 함께 확인한다.

## 실행 검사

2026-11-18, 위 지정 SDK와 별도 Android 에뮬레이터에서 확인한 결과다.

| 항목 | 결과 |
| --- | --- |
| 의존성·잠금 파일 | 지정 Dart에서 `flutter pub get` 성공. 해결된 `pubspec.lock` 포함 |
| 정적 분석 | `flutter analyze` 종료 코드 0 |
| 자동 시험 | `flutter test` 11개 통과 |
| Android 빌드 | x86_64 release APK 빌드 성공 |
| Android 실행 | 앱 1.0.0, Android 16 / API 36 설치·실행 확인 |
| 실제 API | 지역 선택·실제 농도·단위·시각·출처·모델 안내 확인 |
| 통신 실패·복구 | 오류·재시도 안내, 동일 앱 프로세스 유지, 통신 복구 후 조회 확인 |
| 캡처 | 실제 앱 원본 PNG 8장, 각 2MB 이하. 촬영 조건은 `screenshots/README.md` |
| 제출 파일 검사 | 필수 파일·캡처 참조·잠금 파일·설정 플레이스홀더·민감값 패턴·ZIP 무결성 검사 |

가상 응답을 이용한 자동 시험과 실제 Android·API 시험은 구분한다. iOS, ARM 실물 기기, API 24 기기, 장시간 운영과 정량 성능은 미검증이다. 이번 수정은 SDK 조건·잠금 파일·문서·캡처 구성에 적용했으며 원본 단계의 Dart 기능 코드는 바꾸지 않았다.

## 프로젝트 구조와 제출 제외 대상

```text
app/                   Flutter 소스·Android 프로젝트·시험·잠금 파일
README.md              화면 구성·데이터·설정·실행·확인 방법
.env.example           실제 값 없는 설정 예시
screenshots/           순서 번호를 붙인 실제 PNG와 촬영 조건
SUBMISSION_MANIFEST.json  제출 파일별 SHA-256
```

실제 `.env`·`.env.local`, `local.properties`, `.dart_tool/`, `build/`, `.gradle/`, `node_modules/`, `Pods/`, `DerivedData/`, `.local/`, IDE 캐시, APK/AAB, 로그, 인증 토큰·서비스 계정·서명 키와 불필요한 base64 생성물은 제외한다. Gradle Wrapper JAR은 프로젝트 실행용 파일이며 포함해도 되는 선택 파일이다.

선택 항목인 프롬프트 로그는 이번 제출본에서 제외했다. 기존 제출 ZIP·원본 PDF·현재 3단계 작업은 별도로 보존했다. 이 제출본에는 해당 단계의 기능만 포함한다.
