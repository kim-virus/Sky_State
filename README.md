# Sky State · 4단계

Flutter로 만든 지역별 대기 정보 앱이다. 국내 지역 검색, 현재 대기질·날씨와 7일 날씨 예보, 즐겨찾기·익명 동기화에 한국어·영어·중국어(간체) 화면과 온디바이스 번역을 제공한다. 대기질은 실제 Open-Meteo CAMS 응답을 사용하며 **모델 추정값이며 관측값이 아님**을 표시한다. 미래 미세먼지 예보는 제공하지 않는다.

## 번역 라이브러리

| 구분 | 라이브러리·버전 |
| --- | --- |
| Flutter 연결 패키지 | `google_mlkit_translation 1.0.3` |
| Android 번역 SDK | ML Kit Translation `17.0.3` |

영어 안내문을 한국어·중국어로 번역한다. 고정 문구는 ARB로 즉시 표시하고 바뀌는 안내문만 ML Kit에 전달한다. 성공한 번역은 언어·원문 해시·문구 버전으로 최대 200개까지 캐시한다. 지역 고유명사는 공개 지역 목록의 한글·영문 이름을 사용한다. 기계 번역 특유의 조사·어순이 일부 남아 있으며 전문 감수를 마친 번역으로 주장하지 않는다.

참고: [ML Kit Android 번역](https://developers.google.com/ml-kit/language/translation/android), [번역 이용 지침](https://developers.google.com/ml-kit/language/translation/translation-terms), [Google Translate 출처 표시](https://cloud.google.com/translate/attribution). Flutter 연결 패키지는 커뮤니티 패키지이며 별도 번역 서버·번역 API 비밀키를 사용하지 않는다.

## 지원 언어

한국어, 영어, 중국어 간체를 지원한다. 영어는 원문이며 별도 영어 모델 다운로드가 필요하지 않다.

## 모델 관리 방식

설정 → 오프라인 언어 모델에서 한국어·중국어 모델을 **Wi-Fi 연결 상태에서** 다운로드한다. 설치가 끝나면 상세 화면의 현재 상태 안내를 확인한다. 모델은 약 30MB로 안내하지만 실제 용량·다운로드 시간은 환경에 따라 다르다. 앱 재실행 후에도 언어와 설치 상태가 유지된다.

다운로드는 진행 막대·상태 안내로 표시한다. SDK가 정확한 바이트 진행률과 진행 중 취소 API를 제공하지 않으므로 가짜 백분율·취소 완료를 표시하지 않는다. 화면을 나가도 진행 중인 작업을 유지하며 완료 후 삭제할 수 있다. 앱 프로세스가 종료되면 재실행 시 실제 설치 상태를 다시 확인한다. 번역 엔진이 예외를 반환했을 때 원문을 유지하는 분기는 자동 검사로 확인한다.

## 실행 절차

| 항목 | 실행·검증 환경 |
| --- | --- |
| 앱 | Sky State **1.3.1+7** / Android 패키지 `kr.skystate.sky_state` |
| 프레임워크 | **Flutter 3.47.5 stable / Dart 3.13.4** |
| 빌드 | Windows, Java 21, Android SDK 36, Gradle 9.3.1 |
| 검증 기기 | `SkyState_Assessment_3475`, `SkyState_Assessment_3475_B` / Android 16·API 36 / x86_64 / 720×1600·280dpi |

1. ZIP을 **영문 경로**에 풀고 지정 버전의 [Flutter SDK](https://docs.flutter.dev/install/archive), Android SDK와 Java 21을 준비한다. `flutter --version`, `flutter doctor`로 확인한다. `app/pubspec.lock`과 `app/android/gradle/wrapper/gradle-wrapper.properties`를 유지한다. `pubspec.yaml`에 Dart SDK `3.13.4`와 Flutter SDK `3.47.5` 조건을 명시했다.
2. 압축을 푼 최상위 폴더에서 `.env.example`을 `.env.local`로 복사한다. 기존 실제 설정은 덮어쓰지 않는다.

```powershell
if (!(Test-Path -LiteralPath '.env.local')) {
  Copy-Item -LiteralPath '.env.example' -Destination '.env.local'
}
```

3. 로컬 파일의 `API_BASE_URL`에는 [Open-Meteo 대기질 API 문서](https://open-meteo.com/en/docs/air-quality-api)의 HTTPS 엔드포인트를, `WEATHER_API_BASE_URL`에는 [날씨 API 문서](https://open-meteo.com/en/docs)의 HTTPS 엔드포인트를 입력한다. 좌표와 요청 항목은 앱이 추가한다. 두 API는 서로 다르며 키 없는 비상업·교육용 이용 조건과 출처 표시 조건을 따른다. [이용 조건](https://open-meteo.com/en/terms)을 확인한다.
4. **번역 기능만 확인할 때는 Firebase 설정을 플레이스홀더로 둬도 된다.** 첫 실행에서 ‘동기화는 나중에 설정’을 선택한다. 즐겨찾기·동기화도 사용할 경우 아래 Firebase 준비 내용을 따른다.
5. Android 에뮬레이터 또는 USB 디버깅 기기를 켜고 실행한다. `<android-device-id>`를 `flutter devices`에 나온 ID로 바꾼다.

```powershell
cd app
flutter pub get --enforce-lockfile
flutter gen-l10n
flutter devices
flutter run -d <android-device-id> --dart-define-from-file=../.env.local
```

6. 첫 실행은 언어 선택 → 익명 동기화 설정 또는 나중에 설정 → 홈 순서다. [모델 관리 방식](#모델-관리-방식)에 따라 언어 모델을 준비한 뒤 상세 화면을 확인한다.

**화면 구성**

| 화면 | 역할 |
| --- | --- |
| 첫 언어 선택·동기화 | 사용할 언어를 저장하고 익명 동기화를 연결하거나 나중에 설정 |
| 홈·검색·상세 | 기본 서울·부산·제주, 국내 시·군·구 검색, 현재 대기질·기온·7일 날씨 예보 |
| 상세의 현재 상태 안내 | 현재 대기 등급·날씨에 맞는 영어 문장을 실제 ML Kit로 한국어·중국어 번역 |
| 즐겨찾기 | 공유 목록 최대 20개, 추가·삭제·기기 간 동기화 |
| 설정·언어 모델 | 언어 변경, 모델 다운로드·설치 상태·삭제 확인·실패 안내·재시도 |

**더미 데이터**

일반 앱의 농도·기온·예보는 실제 외부 API 응답이다. 지역 이름·좌표는 공개 지역 목록을 미리 정의하며 누락 값을 0으로 대체하지 않는다. 메뉴·버튼·등급 이름은 `app/lib/l10n/`의 언어별 ARB 207개 항목이다. 동적 안내는 실제 모델 번역이며 번역 결과를 미리 만들어 성공으로 반환하지 않는다. `app/test/`의 가짜 저장소·번역기는 자동 검사에만 사용한다. `app/tool/`의 시험 문장은 앱 자체의 비개인 안내 문장이며 실제 관측값으로 제시하지 않는다.

**Firebase 준비 — 즐겨찾기·동기화 사용 시**

[Firebase 콘솔](https://console.firebase.google.com/)의 Spark 프로젝트에 Android 패키지 `kr.skystate.sky_state`를 등록하고 Authentication의 익명 로그인을 켠다. Cloud Firestore Standard 기본 데이터베이스를 준비하고 `backend/firestore.rules`를 본인 프로젝트의 규칙으로 적용한다. 기존 프로젝트는 새로 만들지 않고 설정을 확인한다. 다운로드한 Android 클라이언트 설정 파일은 개인 로컬 위치에 둔 다음 프로젝트 최상위에서 실행한다.

```powershell
python scripts/configure_firebase_local.py "<google-services.json의 로컬 경로>"
```

Python 3가 필요하며 Firebase 클라이언트 식별자 4개만 `.env.local`에 저장하고 값은 출력하지 않는다. 서비스 계정 키·서버 비밀키는 사용하지 않는다. 기기마다 다른 익명 UID를 사용하고 6자리 영숫자 일회용 코드로 같은 목록의 구성원이 된다. 코드는 서버 시각 기준 10분 동안 한 번만 사용하며 연결 후에는 구성원 권한을 검사한다. 코드 재발급은 기존 연결을 유지한다. 서버 확인 전 저장 성공을 표시하지 않으며 실패 시 마지막으로 확인한 목록을 유지한다.

**설정 공개 범위와 제출 제외**

API 주소와 Firebase 클라이언트 식별자는 실행 시 필요한 공개 설정이다. `.env`나 APK는 비밀 저장소가 아니므로 서버 비밀을 넣지 않는다. 실제 설정은 소스·제출물에서 분리하며 `.env.example`에는 플레이스홀더만 둔다. API 주소는 HTTPS·포트 443만 허용하고 사용자 정보·쿼리·프래그먼트가 있는 설정과 리다이렉트는 허용하지 않는다. Firebase 데이터 접근은 인증과 Firestore 규칙으로 제한한다. 앱에 표시하는 출처·라이선스 링크는 공개 안내 정보다.

ZIP에는 실제 `.env.local`, `google-services.json`, 서비스 계정 키, `local.properties`, `.dart_tool/`, `.gradle/`, `build/`, `node_modules/`, APK, 언어 모델 파일을 넣지 않는다. 선택 제출인 프롬프트 로그와 개발용 번역 비교 보고서는 제외했다.

**실행 검사**

`app/`에서 실행한다.

```powershell
flutter analyze
flutter test
```

검증한 x86_64 에뮬레이터용 release 빌드는 다음과 같다. 개발용 서명을 사용하며 ARM 휴대폰에는 별도 대상 빌드가 필요하다.

```powershell
flutter build apk --release --target-platform android-x64 --split-per-abi --dart-define-from-file=../.env.local
adb -s <android-device-id> install -r build/app/outputs/flutter-apk/app-x86_64-release.apk
```

Windows의 Java `UnixDomainSockets` / `Invalid argument: connect` 오류가 있을 때는 짧은 영문 임시 폴더를 만들고 **현재 PowerShell 세션에만** 설정한 뒤 재시도한다.

```powershell
New-Item -ItemType Directory -Force C:\Temp\sky-state-java | Out-Null
$env:JAVA_TOOL_OPTIONS='-Djdk.net.unixdomain.tmpdir=C:/Temp/sky-state-java'
```

## 처리 시간 측정값

2026-11-18, **1.3.1+7 / 검증 기기 B**에서 측정했다. 모델 설치 후 앱 프로세스를 다시 시작했고 첫 호출·재호출은 캐시를 우회했다. 호스트의 Android 빌드는 끝난 상태였다.

| 언어 | 첫 화면 문구 준비 | 같은 원문 재추론 | 성공 결과 캐시 읽기 |
| --- | ---: | ---: | ---: |
| 한국어 | 1.718484초 | 0.200950초 | 4.217ms |
| 중국어 | 0.676863초 | 0.182524초 | 3.852ms |

**고정 ARB 문구 19개 + 동적 안내문 1개**의 준비 시간이며 API 조회·화면 렌더링·모델 다운로드 시간은 제외한다. 이 대표 화면 조건에서는 2초 이내지만 모든 기기·원문에서의 보장값은 아니다. 1.3.0에서 별도로 수행한 **동적 문장 20개 모두의 순차 추론**은 온라인 2.570~3.045초, 오프라인 3.359~4.972초로 2초를 넘었다. 두 시험을 같은 조건으로 해석하지 않는다. 최초 모델 다운로드는 한국어 14.153초, 중국어 303.447초였고 네트워크·SDK 작업 대기에 따라 더 걸릴 수 있다.

재현 명령은 `app/`에서 실행한다. 시험 진입점은 Firebase에 연결하지 않으며 설치된 모델이 없으면 검증 실패로 처리한다. 시험 후 일반 앱으로 복원한다.

```powershell
flutter run --release -d <test-device-id> -t tool/translation_quality_probe.dart --dart-define=QUALITY_PHASE=final
flutter run --release -d <test-device-id> --dart-define-from-file=../.env.local
```

## 확인 방법

### 번역 동작

- 조작: 영어 홈을 확인한 뒤 설정 → 언어에서 한국어 또는 중국어를 선택한다. 필요한 언어 모델을 다운로드하고 서울 상세의 현재 상태 안내를 연다. ‘영어 원문 보기’로 원문을 비교한다.
- 기대 결과: 메뉴·버튼·등급은 선택 언어로 표시되고, 현재 상태 안내에는 실제 기기 내 번역과 Google Translate 출처가 표시된다. 숫자·단위·데이터 기준 시각은 번역하지 않는다. 구름 조금·흐림과 강수 상태를 구분하고 모델 추정 자료임을 계속 안내한다.
- 스크린샷: 01_language.png, 03_home_en.png, 04_home_ko.png, 07_detail_ko.png, 08_detail_zh.png

### 비행기 모드 번역

- 조작: 온라인에서 모델 설치를 마치고 서울 상세 데이터를 조회한다. 비행기 모드를 켠 다음 Wi-Fi·모바일 데이터도 모두 끈다. 현재 상태 안내의 ‘Google로 번역’ 또는 중국어 ‘使用 Google 翻译’를 누른다.
- 기대 결과: 캐시를 우회한 실제 기기 내 번역이 완료된다. 기존 농도·날씨·기준 시각은 유지된다. 설치 후 번역에는 인터넷이 필요 없지만 새 대기질·날씨 조회와 클라우드 동기화는 오프라인에서 성공한 것처럼 표시하지 않는다.
- 스크린샷: 06_models_installed.png, 08_detail_zh.png, 09_offline_zh.png

실제 한국어·중국어 모델 설치 후 프로세스를 재시작해 최종 대기·날씨 조합 70개씩, 총 140개를 비행기 모드에서 추론했다. 일반 앱에서도 중국어 재번역과 동일 숫자·단위 유지를 확인했다.

### 실패·미지원 언어 안내

- 조작: 설정 → 오프라인 언어 모델에서 중국어 모델을 삭제한 뒤 비행기 모드·Wi-Fi/데이터 꺼짐 상태에서 다운로드한다. 실패 안내를 확인한 다음 Wi-Fi를 복원해 재시도한다. 모델이 없을 때 중국어 상세 안내도 확인한다. 미지원 언어 분기는 `flutter test`와 별도 네이티브 시험으로 확인한다.
- 기대 결과: 모델 없음·실패 시 영어 원문과 기존 데이터를 유지하고 다운로드·재시도를 제공한다. 설치되지 않은 모델을 완료로 표시하지 않는다. 모델 삭제 시 해당 번역 캐시도 삭제하며 고정 UI 문구는 유지한다. 지원하지 않는 언어는 선택 목록에 노출하지 않고 서비스에 미지원 코드가 전달되면 원문을 반환한다.
- 스크린샷: 05_model_downloading.png, 06_models_installed.png, 10_model_failure.png

### 처리 시간 측정값·민감정보 없음

- 조작: 위의 [처리 시간 측정값](#처리-시간-측정값) 절에서 측정 환경·결과를 확인한다. 재측정은 모델 2개가 설치된 별도 검증 기기에서 비행기 모드를 켜고 Wi-Fi·데이터를 끈 뒤 `tool/translation_quality_probe.dart`의 `QUALITY_PHASE=final`로 실행한다. 입력·캡처·제출 파일에 개인정보와 실제 설정값이 없는지 확인한다.
- 기대 결과: 실제 네이티브 추론 시간과 캐시 읽기 시간이 구분되어 기록된다. 사용자 이름·연락처·계정 식별자·동기화 코드를 번역기에 보내거나 제출 캡처에 넣지 않는다. 측정 환경과 조건을 함께 기록한다.
- 스크린샷: 07_detail_ko.png, 08_detail_zh.png, 09_offline_zh.png

**실행 검사 결과**

| 확인 날짜 | 검사 환경·내용 | 결과 |
| --- | --- | --- |
| 2026-12-07 | Flutter 3.47.5 / Dart 3.13.4, 잠금 파일 유지 의존성 해결 | 성공 |
| 2026-12-07 | `flutter analyze` / `flutter test` | 분석 문제 없음 / 자동 시험 **69개 통과** |
| 2026-12-07 | Android x86_64 release 빌드 | 성공 |
| 2026-11-18 | 검증 기기 A·B에서 첫 실행·언어 복원, 모델 설치·유지·삭제, 실패 안내·재시도 | 정상 동작 |
| 2026-11-18 | 한국어·중국어 최종 안내 140개, 캐시 우회·비행기 모드 추론 | 정상 동작 |
| 2026-11-18 | 실제 API 화면, 중국어 오프라인 재번역, 숫자·단위 유지 | 정상 동작 |

자동 시험에는 API 설정 검사, 조회 상태·누락값, 즐겨찾기 상태, 번역·캐시·모델 다운로드 흐름과 3개 언어의 320×640·글자 배율 1.6 화면 검사가 포함된다. 아래 스크린샷은 2026-11-18의 실제 실행 기록이며 촬영 버전·기기는 `screenshots/README.md`에 적었다.

### README 실행 절차·확인 방법 절

- 조작: 이 README의 SDK·설정 준비와 실행 명령을 따라 앱을 실행하고 위 확인 항목을 수행한다. 스크린샷 파일명과 잠금 파일·설정 예시의 존재를 확인한다.
- 기대 결과: 실행 명령, 프레임워크·SDK 버전, 실행 기기와 각 항목의 조작·기대 결과·스크린샷을 확인할 수 있다. 제출 설정 예시에는 플레이스홀더만 있고 설치·빌드 폴더는 없다.

시험 데이터: 기본 서울·부산·제주와 공개 국내 지역 이름, 실제 Open-Meteo 응답. 07·08번 화면의 PM10 17.9 μg/m³, PM2.5 15.6 μg/m³, 기온 5.5 °C는 촬영 당시 실제 모델 응답이며 소스의 고정 수치가 아니다. 시험 입력·캡처에 실명·연락처·이메일·실제 연결 코드는 없다.

네트워크: API 조회·클라우드·모델 최초 다운로드는 온라인, 설치 후 번역 검증은 비행기 모드 + Wi-Fi/모바일 데이터 꺼짐이다. 기기 시간대가 UTC인 캡처에는 기준 시각 옆에 `UTC+00:00`을 표시하며 7일 날씨 예보 날짜는 KST 기준이다.

캡처: `screenshots/`의 PNG **10장**, 각 2MB 이하. 첫 흐름·홈·모델 관리 화면은 1.3.0 검증, 최신 안내·중국어 오프라인 화면은 1.3.1 검증에서 촬영했다. [화면별 촬영·확인 내용](screenshots/README.md)에 구분하며 이미지를 합성하거나 수치를 수정하지 않았다.
