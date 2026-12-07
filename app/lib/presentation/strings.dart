import '../domain/air_quality.dart';
import '../domain/air_quality_repository.dart';
import '../domain/weather.dart';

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

  static const selectedRegion = '선택한 지역';
  static const search = '지역 검색';
  static const searchHint = '서울시 중구 또는 Seoul Jung-gu';
  static const searchHelp = '국내 시·군·구 이름을 한글 또는 영문으로 입력하세요.';
  static const searchScope = '동·도로명주소·관광지는 검색 범위에 포함되지 않습니다.';
  static const searchLength = '검색어는 공백을 제외한 내용이 있는 1~50자로 입력하세요.';
  static const searchResults = '지역 검색 결과';
  static const resultsLimit = '후보는 최대 10개입니다. 상위 지역명을 함께 입력하면 범위를 좁힐 수 있습니다.';
  static const modelDataNotice = '모델 추정값이며 관측값이 아님';
  static const clearSearch = '검색어 지우기';
  static const noSearchResults = '일치하는 지역이 없습니다';
  static const noSearchHelp = '이름과 띄어쓰기를 확인하거나 시·군·구 이름으로 다시 검색하세요.';
  static const catalogError = '지역 목록을 불러오지 못했습니다. 앱을 다시 실행해 주세요.';
  static const searchSource =
      '지명·대표 좌표: GeoNames · CC BY 4.0\n2026-11-03 자료 기준. 행정구역 개편 반영이 늦을 수 있습니다.';
  static const anotherRegion = '다른 지역 검색';
  static const backHome = '초기 화면으로';
  static const refresh = '새로고침';
  static const load = '조회하기';
  static const emptyTitle = '대기 정보가 없습니다';
  static const emptyHelp =
      '선택한 지역의 현재 시점 모델 자료가 제공되지 않았습니다. 잠시 뒤 다시 조회하거나 다른 지역을 선택하세요.';
  static const networkTitle = '인터넷에 연결하지 못했습니다';
  static const timeoutTitle = '응답 시간이 초과되었습니다';
  static const serviceTitle = '서비스를 이용할 수 없습니다';
  static const formatTitle = '자료를 읽을 수 없습니다';
  static const idleTitle = '대기 정보를 조회해 주세요';
  static const weather = '현재 기온';
  static const currentWeather = '현재 날씨';
  static const weatherSource = '날씨 출처: Open-Meteo · CC BY 4.0';
  static const weatherNotice = '현재 날씨는 모델 추정값이며 관측값이 아닙니다.';
  static const weatherMissing = '현재 기온 자료가 없습니다';
  static const weatherFailure = '날씨 정보를 가져오지 못했습니다';
  static const apparentTemperature = '체감온도';
  static const humidity = '습도';
  static const forecast = '7일 날씨 예보';
  static const forecastHelp = '오늘 포함 · 한국 시간(KST) 기준\n좌우로 넘겨 날짜별 예보를 확인하세요.';
  static const forecastEmpty = '제공된 날씨 예보가 없습니다.';
  static const forecastFailure = '날씨 예보를 읽지 못했습니다. 현재 날씨는 아래 기준 시각의 자료입니다.';
  static const forecastPartial = '일부 날짜 또는 항목의 예보 자료가 없습니다.';
  static const forecastNotice = '날씨 모델의 예측 자료이며 이후 갱신될 수 있습니다.';
  static const forecastFetchedAt = '예보 조회 시각';
  static const currentWeatherTime = '현재 날씨 데이터 기준 시각';
  static const today = '오늘';
  static const maximum = '최고';
  static const minimum = '최저';

  static String condition(WeatherCondition value) => switch (value) {
    WeatherCondition.clear => '맑음',
    WeatherCondition.mainlyClear => '대체로 맑음',
    WeatherCondition.partlyCloudy => '구름 조금',
    WeatherCondition.overcast => '흐림',
    WeatherCondition.fog => '안개',
    WeatherCondition.drizzle => '이슬비',
    WeatherCondition.freezingRain => '어는 비',
    WeatherCondition.rain => '비',
    WeatherCondition.showers => '소나기',
    WeatherCondition.snow => '눈',
    WeatherCondition.snowShowers => '소낙눈',
    WeatherCondition.thunderstorm => '뇌우',
    WeatherCondition.unknown => '날씨 정보 없음',
  };
  static const storageFailure =
      '선택 지역을 저장하거나 복원하지 못했습니다. 다음 실행에서는 기본 지역이 표시될 수 있습니다.';
  static const saveAgain = '지역 저장 재시도';

  static String failureTitle(FailureKind kind) => switch (kind) {
    FailureKind.network => networkTitle,
    FailureKind.timeout => timeoutTitle,
    FailureKind.service => serviceTitle,
    FailureKind.invalidData => formatTitle,
    FailureKind.configuration => configTitle,
  };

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
    FailureKind.service => '정보 서비스가 응답하지 못했습니다. 잠시 뒤 다시 시도하세요.',
    FailureKind.invalidData => '받은 자료의 형식을 확인할 수 없습니다. 잠시 뒤 다시 시도하세요.',
    FailureKind.configuration => configHelp,
  };
}
