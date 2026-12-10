// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'Sky State';

  @override
  String get tagline => '여행지의 공기를 확인하세요';

  @override
  String get defaultRegions => '기본 지역';

  @override
  String get chooseRegion => '지역을 선택하면 최신 자료를 조회합니다';

  @override
  String get currentAir => '현재 시점 대기 정보';

  @override
  String get detail => '대기 정보 상세';

  @override
  String get loading => '대기 정보를 불러오는 중…';

  @override
  String get retry => '다시 시도';

  @override
  String get noValue => '자료 없음';

  @override
  String get partial => '일부 항목의 자료가 없습니다. 전체 등급을 판단할 수 없습니다.';

  @override
  String get empty => '현재 시점에 제공된 대기 자료가 없습니다.';

  @override
  String get referenceTime => '데이터 기준 시각';

  @override
  String get deviceTime => '기기 시간대';

  @override
  String get source => '데이터 출처';

  @override
  String get stale => '3시간 이상 지난 자료입니다. 최신 상태와 다를 수 있습니다.';

  @override
  String get gradeNote =>
      '환경부 농도 구간을 적용한 참고 등급입니다. 공식 통합대기환경지수나 미세먼지 예보가 아닙니다.';

  @override
  String get overallNote => 'PM10·PM2.5 중 더 나쁜 등급 기준';

  @override
  String get modelNote =>
      'CAMS 전 지구 모델의 지역 대표 좌표 자료입니다. 측정소 관측값이나 도시 전체의 평균이 아닙니다.';

  @override
  String get transformNote => '원자료의 농도를 소수점 첫째 자리로 표시하고 참고 등급으로 변환했습니다.';

  @override
  String get linkFailed => '링크를 열지 못했습니다. 아래 주소를 복사해 브라우저에서 확인하세요.';

  @override
  String get configTitle => '실행 설정이 필요합니다';

  @override
  String get configHelp =>
      'README의 안내에 따라 .env.local에 공개 API 주소를 입력한 뒤 앱을 다시 실행하세요. 비밀키를 입력하지 마세요.';

  @override
  String get selectedRegion => '선택한 지역';

  @override
  String get search => '지역 검색';

  @override
  String get searchHint => '서울시 중구 또는 Seoul Jung-gu';

  @override
  String get searchHelp => '국내 시·군·구 이름을 한글 또는 영문으로 입력하세요.';

  @override
  String get searchScope => '동·도로명주소·관광지는 검색 범위에 포함되지 않습니다.';

  @override
  String get searchLength => '검색어는 공백을 제외한 내용이 있는 1~50자로 입력하세요.';

  @override
  String get searchResults => '지역 검색 결과';

  @override
  String get resultsLimit => '후보는 최대 10개입니다. 상위 지역명을 함께 입력하면 범위를 좁힐 수 있습니다.';

  @override
  String get modelDataNotice => '모델 추정값이며 관측값이 아님';

  @override
  String get clearSearch => '검색어 지우기';

  @override
  String get noSearchResults => '일치하는 지역이 없습니다';

  @override
  String get noSearchHelp => '이름과 띄어쓰기를 확인하거나 시·군·구 이름으로 다시 검색하세요.';

  @override
  String get catalogError => '지역 목록을 불러오지 못했습니다. 앱을 다시 실행해 주세요.';

  @override
  String get searchSource =>
      '지명·대표 좌표: GeoNames · CC BY 4.0\n2026-11-03 자료 기준. 행정구역 개편 반영이 늦을 수 있습니다.';

  @override
  String get anotherRegion => '다른 지역 검색';

  @override
  String get backHome => '초기 화면으로';

  @override
  String get refresh => '새로고침';

  @override
  String get load => '조회하기';

  @override
  String get emptyTitle => '대기 정보가 없습니다';

  @override
  String get emptyHelp =>
      '선택한 지역의 현재 시점 모델 자료가 제공되지 않았습니다. 잠시 뒤 다시 조회하거나 다른 지역을 선택하세요.';

  @override
  String get networkTitle => '인터넷에 연결하지 못했습니다';

  @override
  String get timeoutTitle => '응답 시간이 초과되었습니다';

  @override
  String get serviceTitle => '서비스를 이용할 수 없습니다';

  @override
  String get formatTitle => '자료를 읽을 수 없습니다';

  @override
  String get idleTitle => '대기 정보를 조회해 주세요';

  @override
  String get weather => '현재 기온';

  @override
  String get currentWeather => '현재 날씨';

  @override
  String get weatherSource => '날씨 출처: Open-Meteo · CC BY 4.0';

  @override
  String get weatherNotice => '현재 날씨는 모델 추정값이며 관측값이 아닙니다.';

  @override
  String get weatherMissing => '현재 기온 자료가 없습니다';

  @override
  String get weatherFailure => '날씨 정보를 가져오지 못했습니다';

  @override
  String get apparentTemperature => '체감온도';

  @override
  String get humidity => '습도';

  @override
  String get forecast => '7일 날씨 예보';

  @override
  String get forecastHelp => '오늘 포함 · 한국 시간(KST) 기준\n좌우로 넘겨 날짜별 예보를 확인하세요.';

  @override
  String get forecastEmpty => '제공된 날씨 예보가 없습니다.';

  @override
  String get forecastFailure => '날씨 예보를 읽지 못했습니다. 현재 날씨는 아래 기준 시각의 자료입니다.';

  @override
  String get forecastPartial => '일부 날짜 또는 항목의 예보 자료가 없습니다.';

  @override
  String get forecastNotice => '날씨 모델의 예측 자료이며 이후 갱신될 수 있습니다.';

  @override
  String get forecastFetchedAt => '예보 조회 시각';

  @override
  String get currentWeatherTime => '현재 날씨 데이터 기준 시각';

  @override
  String get today => '오늘';

  @override
  String get maximum => '최고';

  @override
  String get minimum => '최저';

  @override
  String get storageFailure =>
      '선택 지역을 저장하거나 복원하지 못했습니다. 다음 실행에서는 기본 지역이 표시될 수 있습니다.';

  @override
  String get saveAgain => '지역 저장 재시도';

  @override
  String get home => '홈';

  @override
  String get settings => '설정';

  @override
  String get favorites => '즐겨찾기';

  @override
  String get sync => '기기 간 동기화';

  @override
  String get favoritesEmpty => '아직 즐겨찾기가 없습니다';

  @override
  String get codeNotice =>
      '코드는 10분 동안 한 번만 사용할 수 있습니다. 코드를 아는 사람은 내 즐겨찾기에 연결할 수 있으니 본인의 다른 기기에만 전달하세요.';

  @override
  String get favoritesConfiguration =>
      '클라우드 연결 설정이 필요합니다. Firebase 설정과 익명 인증 활성화를 확인해 주세요. 대기질 조회는 계속 사용할 수 있습니다.';

  @override
  String get favoritesNetwork =>
      '클라우드에 연결하지 못했습니다. 인터넷 연결을 확인한 뒤 다시 시도해 주세요. 기존 목록은 유지됩니다.';

  @override
  String get favoritesPermission =>
      '접근 권한이 없거나 연결 코드가 만료되었습니다. 연결 상태를 확인해 주세요. 권한이 해제된 목록은 표시하지 않습니다.';

  @override
  String get favoritesLimit => '즐겨찾기는 최대 20개입니다. 기존 지역을 삭제한 뒤 추가해 주세요.';

  @override
  String get favoritesInvalidCode => '연결 코드를 확인해 주세요. 영문 대문자와 숫자 6자리를 입력하세요.';

  @override
  String get favoritesExpiredCode => '연결 코드가 만료되었습니다. 원래 기기에서 새 코드를 만들어 주세요.';

  @override
  String get favoritesUsedCode => '이미 사용한 코드입니다. 원래 기기에서 새 코드를 만들어 주세요.';

  @override
  String get favoritesUncertain =>
      '서버 처리 결과를 아직 확인하지 못했습니다. 연결 상태 확인을 눌러 저장 결과를 다시 조회해 주세요.';

  @override
  String get favoritesInvalidData => '즐겨찾기 자료를 읽지 못했습니다. 앱 버전과 연결 상태를 확인해 주세요.';

  @override
  String get favoritesService =>
      '즐겨찾기 작업을 완료하지 못했습니다. 기존 목록을 유지하며 다시 시도할 수 있습니다.';

  @override
  String get failureNetwork => '인터넷에 연결하지 못했습니다. 연결 상태를 확인한 뒤 다시 시도하세요.';

  @override
  String get failureTimeout => '10초 안에 응답을 받지 못했습니다. 잠시 뒤 다시 시도하세요.';

  @override
  String get failureService => '정보 서비스가 응답하지 못했습니다. 잠시 뒤 다시 시도하세요.';

  @override
  String get failureInvalidData => '받은 자료의 형식을 확인할 수 없습니다. 잠시 뒤 다시 시도하세요.';

  @override
  String get gradeGood => '좋음';

  @override
  String get gradeModerate => '보통';

  @override
  String get gradeBad => '나쁨';

  @override
  String get gradeVeryBad => '매우 나쁨';

  @override
  String get gradeUnknown => '판단 불가';

  @override
  String get conditionClear => '맑음';

  @override
  String get conditionMainlyClear => '대체로 맑음';

  @override
  String get conditionPartlyCloudy => '구름 조금';

  @override
  String get conditionOvercast => '흐림';

  @override
  String get conditionFog => '안개';

  @override
  String get conditionDrizzle => '이슬비';

  @override
  String get conditionFreezingRain => '어는 비';

  @override
  String get conditionRain => '비';

  @override
  String get conditionShowers => '소나기';

  @override
  String get conditionSnow => '눈';

  @override
  String get conditionSnowShowers => '소낙눈';

  @override
  String get conditionThunderstorm => '뇌우';

  @override
  String get conditionUnknown => '날씨 정보 없음';

  @override
  String get pm10Description => '미세먼지';

  @override
  String get pm25Description => '초미세먼지';

  @override
  String get loadingShort => '조회 중…';

  @override
  String get loadFailedShort => '조회 실패 · 눌러서 다시 조회';

  @override
  String get airMissingShort => '대기 자료 없음';

  @override
  String deleteRegion(String name) {
    return '$name 삭제';
  }

  @override
  String get searchCity => '도시 또는 지역 검색';

  @override
  String get cancel => '취소';

  @override
  String get confirm => '확인';

  @override
  String get connectTitle => '다른 기기의 목록으로 연결할까요?';

  @override
  String get connectHelp =>
      '현재 목록을 합치거나 삭제하지 않고 연결한 목록으로 전환합니다. 본인이 생성한 코드만 입력해 주세요.';

  @override
  String get connectedNotice => '연결되었습니다. 같은 목록을 사용합니다.';

  @override
  String get syncHeadline => '내 다른 기기에서도 같은 즐겨찾기';

  @override
  String get anonymousHelp =>
      '이메일이나 전화번호 없이 연결합니다. 기기마다 익명 계정은 다르며, 연결한 계정만 같은 목록에 접근합니다.';

  @override
  String get createCode => '새 코드 만들기';

  @override
  String get enterCode => '코드 입력';

  @override
  String get checkCloud => '클라우드 연결 확인';

  @override
  String get ownCode => '내 목록의 연결 코드';

  @override
  String get linkedList => '다른 기기의 목록에 연결됨';

  @override
  String codeTime(String minutes, String seconds) {
    return '유효 시간 $minutes분 $seconds초 · 사용 여부는 서버에서 확인';
  }

  @override
  String get expiredCode => '만료된 코드입니다. 새 코드를 만들어 주세요.';

  @override
  String get codeCopied => '코드를 복사했습니다.';

  @override
  String get copyCode => '코드 복사';

  @override
  String get issueCode => '새 코드 발급';

  @override
  String get newCodeHelp =>
      '새 코드를 만들면 이전 코드는 사용할 수 없습니다. 이미 연결한 기기의 권한은 유지됩니다.';

  @override
  String get ownerCodeOnly => '새 연결 코드는 목록을 만든 기기에서 발급할 수 있습니다.';

  @override
  String get ownList => '내 원래 목록으로 돌아가기';

  @override
  String get enterOtherCode => '다른 기기의 코드 입력';

  @override
  String get connectionCode => '연결 코드';

  @override
  String get codeHint => '영문·숫자 6자리';

  @override
  String get connect => '연결';

  @override
  String get continueList => '이 목록으로 계속';

  @override
  String memberCount(String count) {
    return '연결된 익명 계정 $count개';
  }

  @override
  String get revokeHelp => '이 기기의 계정은 유지됩니다. 접근을 해제한 기기는 새 코드로 다시 연결해야 합니다.';

  @override
  String get revokeTitle => '이 기기의 접근을 해제할까요?';

  @override
  String get revokeBody =>
      '해당 익명 계정은 이 목록을 더 이상 읽거나 수정할 수 없습니다. 즐겨찾기 목록 자체는 유지됩니다.';

  @override
  String revokeDevice(String suffix) {
    return '기기 …$suffix 접근 해제';
  }

  @override
  String get anonymousLoss =>
      '앱 삭제나 데이터 초기화로 익명 계정을 잃을 수 있습니다. 모든 연결 기기를 잃은 경우 이메일·비밀번호로 복구하는 기능은 없습니다.';

  @override
  String get cloudWaiting => '서버 응답을 기다리고 있습니다. 아직 성공이나 실패가 확정되지 않았습니다.';

  @override
  String get cloudChecking => '클라우드에서 확인하고 있습니다…';

  @override
  String get notice => '안내';

  @override
  String get checkConnection => '연결 상태 확인';

  @override
  String get lastConfirmedList => '마지막으로 확인한 목록입니다. 서버의 최신 상태를 확인하고 있습니다.';

  @override
  String get favoritesLimitTitle => '즐겨찾기 한도에 도달했습니다';

  @override
  String get favoritesLimitHelp => '최대 20개까지 저장할 수 있습니다. 기존 지역을 삭제한 뒤 추가해 주세요.';

  @override
  String get manageFavorites => '즐겨찾기 관리';

  @override
  String get removeFavorite => '즐겨찾기에서 삭제';

  @override
  String get addFavorite => '즐겨찾기에 추가';

  @override
  String savedCount(String count) {
    return '저장한 지역 $count / 20';
  }

  @override
  String get favoritesHelp => '지역을 검색하고 하트를 눌러 즐겨찾기에 추가해 주세요.';

  @override
  String get unknownRegion => '이 앱 버전에서 찾을 수 없는 지역입니다. 목록에서 삭제할 수 있습니다.';

  @override
  String get addRegion => '즐겨찾기에 지역 추가';

  @override
  String get combinedSource =>
      '대기질: Open-Meteo · CAMS / 기온: Open-Meteo · CC BY 4.0';

  @override
  String get version => '버전 1.3.1 · 지역별 대기 정보';

  @override
  String get aboutAir => '대기질: Open-Meteo · CAMS\n모델 추정값이며 관측값이 아님';

  @override
  String get aboutWeather => '현재 날씨·7일 예보: Open-Meteo\n자료 이용: CC BY 4.0';

  @override
  String get language => '언어';

  @override
  String get chooseLanguage => '사용할 언어를 선택하세요';

  @override
  String get changeLanguageLater => '설정에서 언제든 변경할 수 있습니다.';

  @override
  String get continueButton => '계속';

  @override
  String get saveLanguage => '언어 저장';

  @override
  String get preferencesFailed => '설정을 저장하지 못했습니다. 다시 시도해 주세요. 기존 설정은 유지됩니다.';

  @override
  String get unsupportedLanguage => '지원하지 않는 언어 설정입니다. 한국어·영어·중국어 중 선택해 주세요.';

  @override
  String get skipSync => '동기화는 나중에 설정';

  @override
  String get skipSyncHelp => '대기·날씨 조회는 바로 사용할 수 있습니다. 동기화는 설정에서 다시 연결하세요.';

  @override
  String get modelManagement => '오프라인 언어 모델';

  @override
  String get modelHelp => '안내문 번역에 사용하는 모델입니다. 최신 대기·날씨 조회에는 인터넷이 필요합니다.';

  @override
  String get modelSize => '예상 약 30 MB · 실제 용량은 모델 버전에 따라 다름';

  @override
  String get englishSource => '영어 원문 · 별도 모델 다운로드 불필요';

  @override
  String get modelChecking => '설치 상태 확인 중…';

  @override
  String get modelAbsent => '설치 안 됨';

  @override
  String get modelInstalled => '설치됨 · 오프라인 번역 가능';

  @override
  String get modelDownloading => 'Wi-Fi 대기 또는 다운로드 중…';

  @override
  String get modelProgressHelp =>
      '다운로드가 완료되면 설치 상태를 확인합니다. 이 화면을 나가도 작업은 계속됩니다.';

  @override
  String get modelDeleting => '삭제 중…';

  @override
  String get modelFailed => '모델 작업을 완료하지 못했습니다';

  @override
  String get modelFailureHelp =>
      'Wi-Fi 연결과 기기 저장 공간을 확인한 뒤 다시 시도하세요. 기존 데이터와 화면 문구는 유지됩니다.';

  @override
  String get download => '다운로드';

  @override
  String get delete => '삭제';

  @override
  String get deleteModelTitle => '언어 모델을 삭제할까요?';

  @override
  String get deleteModelHelp =>
      '이 언어의 AI 번역 캐시도 함께 지웁니다. 메뉴와 저장된 즐겨찾기는 유지됩니다. 다시 번역하려면 모델을 다운로드해야 합니다.';

  @override
  String get refreshModels => '설치 상태 새로고침';

  @override
  String get guidance => '현재 상태 안내';

  @override
  String get translating => '기기에서 번역 중…';

  @override
  String get translationMissing => '이 언어의 모델이 없습니다. 영어 원문을 표시합니다.';

  @override
  String get translationFailed => '번역하지 못했습니다. 영어 원문과 기존 데이터는 유지됩니다.';

  @override
  String get translationUnsupported => '지원하지 않는 번역 언어입니다. 영어 원문을 표시합니다.';

  @override
  String get translateGoogle => 'Google로 번역';

  @override
  String get viewOriginal => '영어 원문 보기';

  @override
  String get automaticTranslation => 'Google Translate 자동 번역 · 오류가 있을 수 있습니다.';

  @override
  String get translationSource => '영어 원문';

  @override
  String get translationInfo =>
      '안내문은 기기 안의 Google ML Kit로 번역합니다. 수치·단위·시각은 번역에 보내지 않습니다.';

  @override
  String get translationDisclaimer =>
      'Google Translate 자동 번역을 사용합니다. Google은 번역의 정확성·신뢰성 및 상품성·특정 목적 적합성·비침해에 관한 명시적 또는 묵시적 보증을 제공하지 않습니다.';

  @override
  String get translationPrivacy =>
      '번역할 안내문을 번역 서버로 전송하지 않습니다. 모델 다운로드에는 네트워크가 필요합니다.';

  @override
  String get monday => '월';

  @override
  String get tuesday => '화';

  @override
  String get wednesday => '수';

  @override
  String get thursday => '목';

  @override
  String get friday => '금';

  @override
  String get saturday => '토';

  @override
  String get sunday => '일';
}
