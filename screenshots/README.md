# 실제 실행 화면

모든 화면은 2026-11-18에 Android 앱을 실제 실행해 캡처했다. 이미지 합성·수치 변경·가짜 결과를 사용하지 않았다.
Flutter 3.47.5 / Dart 3.13.4, Android 16(API 36), x86_64, 720×1600·280dpi 환경이다.
A는 SkyState_Assessment_3475, B는 SkyState_Assessment_3475_B 검증 기기다.
01~06·10번은 최초 4단계(1.3.0), 07~09번은 최종 안내문을 반영한 1.3.1의 캡처다.
최신 제출 소스는 1.3.1+7이며 첫 실행·홈·모델 관리의 동작은 유지된다.

| 파일 | 촬영 버전·기기 | 실제 확인 내용 |
| --- | --- | --- |
| [01_language.png](01_language.png) | 1.3.0 / A | 첫 실행 언어 선택 |
| [02_sync_entry.png](02_sync_entry.png) | 1.3.0 / A | 설정에서 연 빈 동기화 코드 입력 화면 |
| [03_home_en.png](03_home_en.png) | 1.3.0 / A | 영어 홈과 실제 API 목록 |
| [04_home_ko.png](04_home_ko.png) | 1.3.0 / A | 한국어 홈과 실제 API 목록 |
| [05_model_downloading.png](05_model_downloading.png) | 1.3.0 / A | 중국어 모델 온라인 재시도·진행 상태 |
| [06_models_installed.png](06_models_installed.png) | 1.3.0 / A | 한국어·중국어 모델 설치, 영어 원문 안내 |
| [07_detail_ko.png](07_detail_ko.png) | 1.3.1 / B | 최신 한국어 안내·농도·현재 날씨 |
| [08_detail_zh.png](08_detail_zh.png) | 1.3.1 / B | 최신 중국어 안내·같은 농도·현재 날씨 |
| [09_offline_zh.png](09_offline_zh.png) | 1.3.1 / B | 일반 앱 비행기 모드에서 캐시 우회 재번역 |
| [10_model_failure.png](10_model_failure.png) | 1.3.0 / A | 비행기 모드에서 중국어 모델 다운로드 실패·재시도 |

촬영 시각이 다른 화면의 데이터 값은 달라질 수 있다. 07~09번은 동일 조회 데이터를 유지한 화면이다.
02번은 빈 코드 입력란이며 연결 코드·UID·실명·연락처는 없다. 09·10번의 상태 표시줄에 비행기 모드가 보인다.
표시 시각의 UTC+00:00은 검증 기기 시간대이며 일별 날씨 예보의 날짜는 KST 기준이다.
파일명 번호는 README 참조와 화면 확인 순서용이며 촬영 시간순을 뜻하지 않는다. 각 파일은 2MB 이하다.
검증 범위·처리 시간·실행 절차는 [상위 README](../README.md)에 있다.
