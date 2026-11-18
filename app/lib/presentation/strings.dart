import '../domain/air_quality.dart';
import '../domain/air_quality_repository.dart';

/// Keep UI copy together for a later localization stage.
abstract final class Strings {
  static const appName = 'Sky State';
  static const tagline = '여행지의 공기를 확인하세요';
  static const defaultRegions = '기본 지역';
  static const chooseRegion = '지역을 선택하면 최신 자료를 조회합니다';
  static const currentAir = '현재 시점 대기 정보';
  static const detail = '대기 정보 상세';
  static const loading = '대기 정보를 불러오는 중…';
  static const retry = '다시 시도';
  static const noValue = '자료 없음';
  static const partial = '일부 항목의 자료가 없습니다. 전체 등급을 판단할 수 없습니다.';
  static const empty = '현재 시점에 제공된 대기 자료가 없습니다.';
  static const referenceTime = '데이터 기준 시각';
  static const deviceTime = '기기 시간대';
  static const source = '데이터 출처';
  static const stale = '3시간 이상 지난 자료입니다. 최신 상태와 다를 수 있습니다.';
  static const gradeNote =
      '환경부 농도 구간을 적용한 참고 등급입니다. 공식 통합대기환경지수나 미세먼지 예보가 아닙니다.';
  static const overallNote = 'PM10·PM2.5 중 더 나쁜 등급 기준';
  static const modelNote =
      'CAMS 전 지구 모델의 지역 대표 좌표 자료입니다. 측정소 관측값이나 도시 전체의 평균이 아닙니다.';
  static const transformNote = '원자료의 농도를 소수점 첫째 자리로 표시하고 참고 등급으로 변환했습니다.';
  static const linkFailed = '링크를 열지 못했습니다. 아래 주소를 복사해 브라우저에서 확인하세요.';
  static const configTitle = '실행 설정이 필요합니다';
  static const configHelp =
      'README의 안내에 따라 .env.local에 공개 API 주소를 입력한 뒤 앱을 다시 실행하세요. 비밀키를 입력하지 마세요.';

  static String grade(AirGrade grade) => switch (grade) {
    AirGrade.good => '좋음',
    AirGrade.moderate => '보통',
    AirGrade.bad => '나쁨',
    AirGrade.veryBad => '매우 나쁨',
    AirGrade.unknown => '판단 불가',
  };

  static String failure(FailureKind kind) => switch (kind) {
    FailureKind.network => '인터넷에 연결하지 못했습니다. 연결 상태를 확인한 뒤 다시 시도하세요.',
    FailureKind.timeout => '10초 안에 응답을 받지 못했습니다. 잠시 뒤 다시 시도하세요.',
    FailureKind.service => '대기 정보 서비스가 응답하지 못했습니다. 잠시 뒤 다시 시도하세요.',
    FailureKind.invalidData => '대기 자료의 형식을 확인할 수 없습니다. 잠시 뒤 다시 시도하세요.',
    FailureKind.configuration => configHelp,
  };
}
