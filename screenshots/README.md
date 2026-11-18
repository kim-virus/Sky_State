# 1단계 실제 Android 실행 화면

2026-11-18, Flutter 3.47.5 stable / Dart 3.13.4로 빌드한 앱 1.0.0.
SkyState_Assessment_3475, Android 16 / API 36, x86_64, 720×1600 / 280dpi에서 실제 실행했다.
API 응답은 Open-Meteo의 실제 현재 모델 자료이며 관측값으로 표시하지 않는다.
ADB screencap의 원본 PNG이며 이미지 합성·수치 대체·화면 재구성은 하지 않았다.
캡처의 기준 시각 옆에 기기 시간대와 UTC 오프셋을 표시한다. 조회 시점에 따라 값이 달라진다.

| 파일 | 실제 확인 내용 |
| --- | --- |
| 01_home.png | 서울 기본 목록의 실제 API 농도·단위·등급 |
| 02_regions.png | 목록 스크롤 후 부산·제주 |
| 03_seoul_detail.png | 서울 상세의 실제 농도·등급·모델 안내 |
| 04_seoul_source.png | 기준 시각·출처·CC BY 4.0·모델과 변환 안내 |
| 05_busan_detail.png | 부산 선택 후 실제 조회 |
| 06_jeju_detail.png | 제주 선택 후 실제 조회 |
| 07_offline_error.png | 실제 통신 차단 후 실패·재시도 |
| 08_recovered.png | 통신 복원 후 실제 API 조회 복구 |

실패 시험은 비행기 모드 ON과 Wi-Fi·모바일 데이터 OFF에서 진행했다. 재시도 3회에도 앱 프로세스를 유지했고 통신 복원 후 실제 자료 재표시를 확인했다. 시험 후 기기 통신 설정을 원래 상태로 복원했다.

