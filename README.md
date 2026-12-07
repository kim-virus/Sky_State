# Sky State · 3단계

Flutter로 만든 지역별 대기 정보 앱이다. 국내 지역 검색, 현재 대기질·날씨와 7일 날씨 예보, 즐겨찾기 추가·삭제, 익명 인증과 기기 간 동기화를 제공한다. 대기질은 실제 Open-Meteo CAMS 응답을 사용하며 **모델 추정값이며 관측값이 아님**을 표시한다.

## 실행 절차

| 항목 | 실행·검증 환경 |
| --- | --- |
| 앱 | Sky State 1.2.2+5 / Android 패키지 `kr.skystate.sky_state` |
| 프레임워크 | **Flutter 3.47.5 stable / Dart 3.13.4** |
| Android 빌드 | Java 21, Gradle 9.3.1, 최소 Android API 24 |
| 검증 기기 A | `SkyState_Assessment_3475` / Android 16·API 36 / x86_64 |
| 검증 기기 B | `SkyState_Assessment_3475_B` / Android 16·API 36 / x86_64 |
| 실행 화면 | 두 기기 모두 720×1600, 280dpi |

1. 지정 버전의 [Flutter SDK](https://docs.flutter.dev/install/archive), Android SDK와 Java 21을 준비한다. 압축을 영문 경로에 풀고 `flutter --version`, `flutter doctor`로 환경을 확인한다. `app/pubspec.lock`과 `app/android/gradle/wrapper/gradle-wrapper.properties`를 유지한다. `pubspec.yaml`에 Dart SDK `3.13.4`와 Flutter SDK `3.47.5` 조건을 명시했다. 해당 Flutter SDK로 프로젝트 메타데이터를 다시 생성하고 잠금 파일을 해결했다.
2. 프로젝트 최상위에서 `.env.example`을 `.env.local`로 복사한다. 기존 로컬 설정이 있으면 덮어쓰지 않는다. `API_BASE_URL`에는 [대기질 API 문서](https://open-meteo.com/en/docs/air-quality-api)의 HTTPS 엔드포인트를, `WEATHER_API_BASE_URL`에는 [날씨 API 문서](https://open-meteo.com/en/docs)의 HTTPS 엔드포인트를 입력한다. 좌표·요청 항목은 앱이 추가한다.
3. [Firebase 콘솔](https://console.firebase.google.com/)에서 Spark 프로젝트에 Android 패키지 `kr.skystate.sky_state`를 등록한다. Authentication의 **익명(Anonymous)** 제공자를 켜고, Cloud Firestore **Standard 기본 데이터베이스**를 프로덕션 모드로 준비한다. 기존 프로젝트는 중복 생성하지 않고 설정을 확인한다.
4. 내려받은 Android 클라이언트 설정 `google-services.json`을 개인 로컬 위치에 두고 다음 명령을 프로젝트 최상위에서 실행한다. Python 3가 필요하다. Firebase 클라이언트 설정 4개를 `.env.local`에 반영하며 값은 출력하지 않는다. 서비스 계정 키는 사용하지 않는다.

```powershell
python scripts/configure_firebase_local.py "<google-services.json의 로컬 경로>"
```

5. `backend/firestore.rules`를 해당 프로젝트의 Firestore 규칙으로 적용한다. 본인·연결된 구성원의 접근만 허용하는 규칙이며, 모든 사용자를 허용하는 테스트 규칙으로 실행하지 않는다. 아래 규칙 시험은 로컬 시험이며 게시 명령이 아니다.
6. Android 에뮬레이터 또는 USB 디버깅 기기를 켠 뒤 프로젝트 최상위에서 실행한다. `<android-device-id>`는 `flutter devices`에 나온 ID로 바꾼다.

```powershell
cd app
flutter pub get
flutter devices
flutter run -d <android-device-id> --dart-define-from-file=../.env.local
```

두 기기를 시험할 때는 같은 Firebase 프로젝트 설정을 사용해 각각 실행한다. 별도의 로그인 화면 없이 홈으로 시작하며, 즐겨찾기·동기화 기능을 사용할 때 기기별 익명 계정으로 연결한다.

저장 공간이 작은 x86_64 에뮬레이터용 빌드·설치 명령은 `app/`에서 다음과 같다. 이 APK는 개발용 서명을 사용하며 ARM 휴대폰에는 별도 대상 빌드가 필요하다.

```powershell
flutter build apk --release --target-platform android-x64 --split-per-abi --dart-define-from-file=../.env.local
adb -s <android-device-id> install -r build/app/outputs/flutter-apk/app-x86_64-release.apk
```

자동 검사도 `app/`에서 시작한다. 서버 규칙 시험에는 Node.js·npm과 Java 21이 필요하며 로컬 `demo-sky-state`의 Firestore Emulator(127.0.0.1:8085)를 사용한다.

```powershell
flutter analyze
flutter test
cd ../backend
npm ci --ignore-scripts
npm test
```

Windows에서 Java의 `UnixDomainSockets` / `Invalid argument: connect` 오류가 발생하면 짧은 영문 임시 경로를 만들고 **현재 PowerShell 세션에만** 설정한 뒤 실패한 명령을 다시 실행한다. 이번 검증에서도 이 방법을 사용했다.

```powershell
New-Item -ItemType Directory -Force C:\Temp\sky-state-java | Out-Null
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
$env:JAVA_TOOL_OPTIONS = '-Djdk.net.unixdomain.tmpdir=C:/Temp/sky-state-java'
```

## 확인 방법

### 추가·삭제

- 조작: A에서 `Seoul Jung-gu`를 검색해 서울 중구 상세의 하트를 누른다. 부산 중구도 추가하고 즐겨찾기 탭에서 목록을 확인한다. 저장 지역의 삭제 버튼을 누른다.
- 기대 결과: 서버 저장 확인 후 목록·하트·개수가 바뀐다. 같은 지역을 중복 저장하지 않으며 공유 목록 전체의 최대 개수는 20개다. 마지막 지역을 삭제하면 빈 목록 안내가 나온다. 농도·기온은 저장된 지역 ID에 대해 실제 API에서 조회한다.
- 스크린샷: 03_a_favorites.png, 07_a_after_b_delete.png, 09_a_after_recovery.png

### 기기 간 동기화

- 조작: A에서 서울 중구·부산 중구를 저장한다. B의 초기 목록이 비어 있는지 확인한다. A의 설정 → 기기 간 동기화 → 새 코드 발급에서 생성한 코드를 B의 코드 입력에 넣고 연결·확인을 누른다. B에서 부산 중구를 삭제하고 A를 확인한다. 통신 복구 시험 후 B에서 서울 중구를 다시 추가하고 앱을 재실행한다.
- 기대 결과: 서로 다른 익명 계정이 같은 목록의 구성원이 되어 두 기기에 같은 지역이 표시된다. B의 추가·삭제가 A에 반영되고 B 재실행 후에도 연결한 목록이 복원된다. 다른 목록에 연결할 때 기존 목록을 자동 병합·삭제하지 않는다.
- 스크린샷: 03_a_favorites.png, 04_b_before_link.png, 05_sync_entry.png, 06_b_after_link.png, 07_a_after_b_delete.png, 10_b_restored.png

코드는 6자리 영숫자이며 서버 시각 기준 10분 동안 한 번만 사용한다. 코드 소비·구성원 등록·목록 전환은 한 트랜잭션으로 처리한다. 연결 후에는 구성원 권한으로 접근한다. 새 코드 발급은 기존 연결을 유지하며, 소유 기기는 다른 기기의 접근을 해제할 수 있다.

### 익명 인증·실패 안내

- 조작: 이메일·전화번호 입력 없이 두 기기에서 즐겨찾기를 사용한다. B에 서울 중구가 저장된 상태에서 비행기 모드를 켜고 Wi-Fi·모바일 데이터를 끈 뒤 삭제와 재시도를 총 3회 시도한다. 통신을 복구하고 다시 시도한다. 이후 A에서 B의 접근을 해제한다.
- 기대 결과: 통신 차단 중 실패 안내·재시도가 표시되고 마지막으로 확인한 목록과 앱 프로세스가 유지된다. 복구 후 삭제가 서버에 저장되어 A에도 반영된다. 권한을 해제하면 B에서 보호된 목록이 숨겨지고 권한 안내가 나온다.
- 스크린샷: 08_b_save_failure.png, 09_a_after_recovery.png, 11_b_access_revoked.png

서버 확인 전 저장 성공으로 표시하지 않는다. 처리 결과가 불명확하면 성공·실패를 단정하지 않고 연결 상태 확인을 제공한다. Firestore 디스크 영속 캐시는 사용하지 않으며 실행 중 마지막 확인 목록은 메모리에 유지한다. 앱 데이터 삭제로 익명 계정을 잃고 다른 연결 기기도 없다면 기존 목록의 계정 복구를 제공하지 않는다.

### README BaaS 설명

- 조작: 아래 서비스 선택 이유와 접근 구조를 읽고, 실행할 Firebase 프로젝트의 익명 로그인·Firestore 규칙을 확인한다.
- 기대 결과: Firebase 익명 인증으로 기기별 사용자를 식별하고 Cloud Firestore 실시간 구독으로 같은 목록을 동기화한다. 서버 규칙은 본인 프로필·권한이 있는 목록만 허용하며 전체 컬렉션 목록 조회, 비구성원의 목록 접근과 개수 제한 우회를 막는다.
- 스크린샷: 06_b_after_link.png, 12_firestore_rules.jpg

| 용도 | 선택과 이유 |
| --- | --- |
| 익명 인증 | Firebase Authentication: 이메일·비밀번호 없이 기기별 UID를 발급한다. UID를 다른 기기로 복사하지 않는다. |
| 클라우드 저장 | Cloud Firestore: 실시간 구독·트랜잭션·Security Rules를 사용한다. `profiles/{uid}`, `favoriteGroups/{id}`, `syncInvites/{code}`로 프로필·공유 목록·일회용 코드를 구분한다. 즐겨찾기에는 지역 ID를 저장한다. |
| 현재 대기질 | Open-Meteo Air Quality API: 키 없이 현재 PM10·PM2.5 CAMS 모델 자료를 조회한다. 농도·단위·등급·데이터 기준 시각·출처를 함께 표시한다. |
| 현재 날씨·7일 예보 | Open-Meteo Weather API: 현재 기온·체감온도·습도·날씨와 오늘 포함 7일 최고/최저 기온을 조회한다. 일별 날짜는 한국 시간 기준이다. 미래 미세먼지 예보와는 별개다. |

Firebase는 **Spark 무료 범위**의 익명 인증·Firestore Standard·Security Rules를 사용한다. 결제 계정, Cloud Functions, Storage, TTL 자동 삭제는 사용하지 않는다. 초대 만료는 규칙의 서버 시각 검사로 처리한다. 무료 한도 내 사용이며 무제한 사용을 보장하지 않는다. [Firebase 요금제](https://firebase.google.com/docs/projects/billing/firebase-pricing-plans), [Firestore 할당량](https://firebase.google.com/docs/firestore/quotas)

Open-Meteo 무료 API는 비상업·교육용으로 사용하며 호출 제한을 준수해야 한다. 앱에는 자동 주기 갱신이 없고 Open-Meteo / CAMS·Copernicus 출처와 CC BY 4.0을 표시한다. 실제 관측값으로 표현하지 않으며 누락값을 0으로 바꾸지 않는다. [이용 조건](https://open-meteo.com/en/terms), [호출 한도](https://open-meteo.com/en/pricing)

### .env.example만 제출

- 조작: ZIP 최상위 `.env.example`의 6개 항목이 모두 `REPLACE_WITH_...`인지 확인한다. 실제 설정·서명 키·서비스 계정 파일과 빌드·설치 폴더가 ZIP에 없는지 확인한다.
- 기대 결과: 설정 예시는 플레이스홀더만 포함한다. 실행 값은 개인 `.env.local`에서 Dart define으로 전달되며 소스·제출물에 포함되지 않는다. 필요한 잠금 파일과 Firestore 규칙·시험 소스는 포함된다.
- 스크린샷: 해당 없음(제출 파일 확인 항목)

| 설정 이름 | 공개 범위·용도 |
| --- | --- |
| `API_BASE_URL`, `WEATHER_API_BASE_URL` | 공개 HTTPS API 주소. 키 없는 서비스이며 실제 실행 주소는 로컬 설정으로 분리한다. |
| `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID` | Firebase Android 클라이언트 식별 설정. 서버 비밀키가 아니며 APK에서 추출할 수 있다. |

공개 클라이언트 설정을 숨기는 것으로 데이터 접근을 보호하지 않는다. 인증·서버 규칙의 구성원 권한으로 제한한다. API 주소는 HTTPS·443 포트만 허용하며 사용자 정보·쿼리·프래그먼트와 리다이렉트를 허용하지 않는다. [Firebase API 키의 역할](https://firebase.google.com/docs/projects/api-keys)

**유효한 연결 코드를 먼저 아는 사람은 연결할 수 있다.** 10분·한 번 사용·구성원 권한·접근 해제로 제한하지만 서버 전체의 IP별 남용 방지와 App Check는 적용하지 않았다. 공개 운영 전 보완할 부분이다.

제출 제외: 실제 `.env`·`.env.local`, `google-services.json`, `firebase_options.dart`, `.firebaserc`, `local.properties`, 서비스 계정·서명 키·토큰, `.local/`, `.dart_tool/`, `build/`, `.gradle/`, `node_modules/`, IDE 캐시, APK/AAB, 로그. 선택 항목인 프롬프트 로그도 포함하지 않는다.

### 입력 데이터·스크린샷에 실제 개인정보 없음

- 조작: 시험 지역과 `screenshots/`의 01~12번 화면을 확인한다. 이름·이메일·연락처 등 실제 개인정보나 인증·연결 코드가 포함되어 있는지 확인한다.
- 기대 결과: 시험 입력은 공개 지역 이름·지역 ID이며 익명 인증을 사용한다. 앱 화면 11장과 Firestore 규칙 화면 1장은 실제 실행·조회 화면이다. 활성 연결 코드는 촬영하지 않았고 콘솔 캡처는 규칙 패널만 포함한다. 각 PNG/JPG는 2MB 이하이며 총 12장이다.
- 스크린샷: 01_home.png, 03_a_favorites.png, 05_sync_entry.png, 06_b_after_link.png, 08_b_save_failure.png, 12_firestore_rules.jpg

### README 실행 절차·확인 방법 절

- 조작: 위 실행 절차로 앱을 켜고, 확인 방법의 조작을 순서대로 수행한다. 각 항목의 실제 화면을 명시된 캡처와 비교하고 필요하면 자동 검사를 실행한다.
- 기대 결과: 지정 SDK·잠금 파일로 실행 환경을 재현할 수 있고, 기능·실패 처리·접근 권한의 확인 방법과 실제 검증 범위를 구분할 수 있다. API 수치는 조회 시각에 따라 달라진다.
- 스크린샷: 01_home.png, 02_weather_forecast.png, 06_b_after_link.png, 08_b_save_failure.png, 11_b_access_revoked.png

2026-11-26에는 지정 SDK 조건을 유지한 11월 24일 수정본을 기준으로 API 주소의 임시 호스트 검사 한 줄을 수정했다. Dart가 호스트를 소문자로 정규화하므로 `contains('REPLACE')`를 `contains('replace')`로 변경했다. 대문자·소문자·혼합 표기의 임시 호스트 차단과 기존 주소 검사를 확인하는 시험 6개를 추가했다. 의존성 해결, 정적 분석, Flutter 자동 시험 45개(기존 39개 + 설정 검사 6개), Android x86_64 release 빌드를 확인했다. 기기 실행·동기화·보안 규칙 시험·스크린샷은 기존 2026-11-18 기록이며 이번에는 다시 시험하지 않았다.

| 검사 | 결과 |
| --- | --- |
| 지정 SDK 의존성 해결·정적 분석 | Flutter 3.47.5 / Dart 3.13.4에서 성공, 분석 문제 없음 |
| Flutter 자동 시험 | 45개 통과. 기존 39개와 API 주소 설정 검사 6개 |
| 로컬 Firestore 규칙 시험 | 8개 통과. 비구성원 접근 거부, 만료·재발급·일회 사용, 동시 연결, 최대 20개·중복 방지, 접근 해제 포함 |
| Android 빌드·설치 | 2026-11-26 x86_64 release 빌드 성공. 두 기기 설치·실행은 2026-11-18 기록 |
| 실제 API·UI | 대기질 홈, 서울 중구의 현재 날씨·7일 예보 표시 확인 |
| 실제 두 기기 동기화 | A의 2개 지역 저장 → B 코드 연결, B 삭제 → A 반영, B 재추가 → A 반영 확인 |
| 실패·복구 | B 통신 차단 중 저장 실패 3회·기존 목록·프로세스 유지, 복구 후 재시도·A 반영 확인 |
| 연결 유지·접근 해제 | B 재실행 후 연결 목록 복원, A의 접근 해제 후 B의 보호 목록 숨김 확인 |
| 제출 구성 | 11개 실제 캡처·용량·파일명 참조, 필수 파일·잠금 파일, 실제 설정 제외, ZIP 무결성 검사 |

실제 두 기기 반영은 확인했지만 **3초 이내 반영의 정량 측정**은 하지 않았다. iOS·ARM 실물 휴대폰·API 24 기기 실행과 장시간 운영은 미검증이다. 누락값·잘못된 응답·320×640 및 글자 배율 1.6 등 경계는 자동 시험 범위이며 실제 공급자 응답을 강제로 만들어 시험한 것은 아니다. 검증용 기기 첫 부팅 중 Android 시스템 응답 지연이 있었고 안정화 후 위 앱 시험을 수행했다.

시험 데이터: `app/assets/regions_kr.json`의 공개 지역 목록, 검색어 `Seoul Jung-gu`·`Busan Jung-gu`, 기본 서울·부산·제주, 검증용 익명 계정 2개. 농도·날씨는 실제 API 응답이고 더미 수치를 사용하지 않는다. 자동 시험의 가상 응답은 `app/test/`, `backend/test/`에 분리한다.

네트워크: 일반 조회·익명 인증·저장·동기화에는 인터넷을 사용한다. 실패 시험에서는 B의 비행기 모드를 켜고 Wi-Fi·모바일 데이터를 모두 끈 뒤 원래 상태로 복구했다. 로컬 규칙 시험은 에뮬레이터를 사용하며 실제 Firebase 규칙을 배포하지 않는다. 화면의 데이터 기준 시각에는 시간대 오프셋을 표시하고, 일별 예보 날짜는 한국 시간(KST)을 기준으로 한다.
