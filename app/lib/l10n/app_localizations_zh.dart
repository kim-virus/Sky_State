// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'Sky State';

  @override
  String get tagline => '查看目的地的空气质量';

  @override
  String get defaultRegions => '默认地区';

  @override
  String get chooseRegion => '选择地区以获取最新数据';

  @override
  String get currentAir => '当前空气质量';

  @override
  String get detail => '空气质量详情';

  @override
  String get loading => '正在获取空气质量…';

  @override
  String get retry => '重试';

  @override
  String get noValue => '暂无数据';

  @override
  String get partial => '部分数据缺失，无法判断综合等级。';

  @override
  String get empty => '当前暂无空气质量数据。';

  @override
  String get referenceTime => '数据基准时间';

  @override
  String get deviceTime => '设备时区';

  @override
  String get source => '数据来源';

  @override
  String get stale => '数据已超过三小时，可能与当前情况不同。';

  @override
  String get gradeNote => '参考等级采用韩国环境部浓度区间，并非官方综合空气质量指数或颗粒物预报。';

  @override
  String get overallNote => '以 PM10 与 PM2.5 中较差的等级为准';

  @override
  String get modelNote => 'CAMS 全球模型在地区代表坐标处的数据，并非监测站观测值或全市平均值。';

  @override
  String get transformNote => '浓度保留一位小数，并转换为参考等级。';

  @override
  String get linkFailed => '无法打开链接，请将下方地址复制到浏览器中。';

  @override
  String get configTitle => '需要配置';

  @override
  String get configHelp => '请按 README 在 .env.local 中填写公开 API 地址后重新启动。请勿填写密钥。';

  @override
  String get selectedRegion => '已选地区';

  @override
  String get search => '搜索地区';

  @override
  String get searchHint => 'Seoul Jung-gu / 서울시 중구';

  @override
  String get searchHelp => '请使用韩文或英文搜索韩国市、郡、区。';

  @override
  String get searchScope => '不支持洞、街道地址和旅游景点搜索。';

  @override
  String get searchLength => '请输入 1–50 个字符，不能全为空格。';

  @override
  String get searchResults => '地区搜索结果';

  @override
  String get resultsLimit => '最多显示十个结果，可添加上级城市或道名缩小范围。';

  @override
  String get modelDataNotice => '模型估算值，并非观测值';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get noSearchResults => '未找到匹配地区';

  @override
  String get noSearchHelp => '请检查名称或重新输入市、郡、区名称。';

  @override
  String get catalogError => '无法加载地区列表，请重新启动应用。';

  @override
  String get searchSource =>
      '地名与代表坐标：GeoNames · CC BY 4.0\n目录日期为 2026-11-03，行政区划变更可能延迟更新。';

  @override
  String get anotherRegion => '搜索其他地区';

  @override
  String get backHome => '返回首页';

  @override
  String get refresh => '刷新';

  @override
  String get load => '获取数据';

  @override
  String get emptyTitle => '暂无空气质量数据';

  @override
  String get emptyHelp => '此地区暂无当前模型数据，请稍后重试或选择其他地区。';

  @override
  String get networkTitle => '无法连接互联网';

  @override
  String get timeoutTitle => '请求超时';

  @override
  String get serviceTitle => '服务暂不可用';

  @override
  String get formatTitle => '无法读取数据';

  @override
  String get idleTitle => '请获取空气质量数据';

  @override
  String get weather => '当前气温';

  @override
  String get currentWeather => '当前天气';

  @override
  String get weatherSource => '天气来源：Open-Meteo · CC BY 4.0';

  @override
  String get weatherNotice => '当前天气为模型估算值，并非观测值。';

  @override
  String get weatherMissing => '暂无气温数据';

  @override
  String get weatherFailure => '无法获取天气信息';

  @override
  String get apparentTemperature => '体感温度';

  @override
  String get humidity => '湿度';

  @override
  String get forecast => '七天天气预报';

  @override
  String get forecastHelp => '含今天 · 韩国标准时间（KST）\n左右滑动查看每日预报。';

  @override
  String get forecastEmpty => '暂无天气预报。';

  @override
  String get forecastFailure => '无法读取预报，当前天气采用下方基准时间的数据。';

  @override
  String get forecastPartial => '部分日期或预报数据缺失。';

  @override
  String get forecastNotice => '天气模型预测可能随更新而变化。';

  @override
  String get forecastFetchedAt => '预报获取时间';

  @override
  String get currentWeatherTime => '天气数据基准时间';

  @override
  String get today => '今天';

  @override
  String get maximum => '最高';

  @override
  String get minimum => '最低';

  @override
  String get storageFailure => '无法保存或恢复所选地区，下次启动可能显示默认地区。';

  @override
  String get saveAgain => '重试保存地区';

  @override
  String get home => '首页';

  @override
  String get settings => '设置';

  @override
  String get favorites => '收藏';

  @override
  String get sync => '同步收藏';

  @override
  String get favoritesEmpty => '暂无收藏';

  @override
  String get codeNotice => '代码十分钟内有效且只能使用一次。知道代码的人即可连接收藏，请仅提供给自己的其他设备。';

  @override
  String get favoritesConfiguration => '需要配置云端，请检查 Firebase 设置与匿名登录。仍可查询空气质量。';

  @override
  String get favoritesNetwork => '无法连接云端，请检查网络后重试。原列表会保留。';

  @override
  String get favoritesPermission => '无访问权限或代码已过期，请检查连接。已撤销权限的列表不会显示。';

  @override
  String get favoritesLimit => '最多可收藏二十个地区，请先删除已有地区。';

  @override
  String get favoritesInvalidCode => '请输入由大写英文字母和数字组成的六位代码。';

  @override
  String get favoritesExpiredCode => '代码已过期，请在原设备上创建新代码。';

  @override
  String get favoritesUsedCode => '代码已被使用，请在原设备上创建新代码。';

  @override
  String get favoritesUncertain => '尚未确认服务器处理结果，请检查连接以重新获取保存结果。';

  @override
  String get favoritesInvalidData => '无法读取收藏，请检查应用版本及连接状态。';

  @override
  String get favoritesService => '无法完成收藏操作，原列表会保留，可再次尝试。';

  @override
  String get failureNetwork => '无法连接互联网，请检查网络后重试。';

  @override
  String get failureTimeout => '十秒内未收到响应，请稍后重试。';

  @override
  String get failureService => '数据服务未响应，请稍后重试。';

  @override
  String get failureInvalidData => '无法读取数据格式，请稍后重试。';

  @override
  String get gradeGood => '优';

  @override
  String get gradeModerate => '良';

  @override
  String get gradeBad => '较差';

  @override
  String get gradeVeryBad => '很差';

  @override
  String get gradeUnknown => '无法判断';

  @override
  String get conditionClear => '晴';

  @override
  String get conditionMainlyClear => '大致晴朗';

  @override
  String get conditionPartlyCloudy => '少云';

  @override
  String get conditionOvercast => '阴';

  @override
  String get conditionFog => '雾';

  @override
  String get conditionDrizzle => '毛毛雨';

  @override
  String get conditionFreezingRain => '冻雨';

  @override
  String get conditionRain => '雨';

  @override
  String get conditionShowers => '阵雨';

  @override
  String get conditionSnow => '雪';

  @override
  String get conditionSnowShowers => '阵雪';

  @override
  String get conditionThunderstorm => '雷暴';

  @override
  String get conditionUnknown => '暂无天气数据';

  @override
  String get pm10Description => '颗粒物';

  @override
  String get pm25Description => '细颗粒物';

  @override
  String get loadingShort => '正在获取…';

  @override
  String get loadFailedShort => '获取失败 · 点击重试';

  @override
  String get airMissingShort => '暂无空气数据';

  @override
  String deleteRegion(String name) {
    return '删除 $name';
  }

  @override
  String get searchCity => '搜索城市或地区';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '确认';

  @override
  String get connectTitle => '连接其他设备的列表？';

  @override
  String get connectHelp => '切换到连接的列表，不会合并或删除当前列表。请仅输入自己创建的代码。';

  @override
  String get connectedNotice => '已连接，两台设备将使用同一列表。';

  @override
  String get syncHeadline => '在其他设备上使用相同收藏';

  @override
  String get anonymousHelp => '无需邮箱或电话号码。各设备的匿名账号不同，仅已连接的账号可以访问同一列表。';

  @override
  String get createCode => '创建新代码';

  @override
  String get enterCode => '输入代码';

  @override
  String get checkCloud => '检查云端连接';

  @override
  String get ownCode => '此列表的连接代码';

  @override
  String get linkedList => '已连接其他设备的列表';

  @override
  String codeTime(String minutes, String seconds) {
    return '有效期 $minutes分 $seconds秒 · 使用状态由服务器确认';
  }

  @override
  String get expiredCode => '代码已过期，请创建新代码。';

  @override
  String get codeCopied => '已复制代码。';

  @override
  String get copyCode => '复制代码';

  @override
  String get issueCode => '生成新代码';

  @override
  String get newCodeHelp => '新代码将使旧代码失效，已连接设备的权限不变。';

  @override
  String get ownerCodeOnly => '只有创建列表的设备可以生成新连接代码。';

  @override
  String get ownList => '返回我的原列表';

  @override
  String get enterOtherCode => '输入另一台设备的代码';

  @override
  String get connectionCode => '连接代码';

  @override
  String get codeHint => '六位英文字母和数字';

  @override
  String get connect => '连接';

  @override
  String get continueList => '使用此列表继续';

  @override
  String memberCount(String count) {
    return '已连接匿名账号：$count';
  }

  @override
  String get revokeHelp => '此设备的账号会保留，被撤销权限的设备需使用新代码重新连接。';

  @override
  String get revokeTitle => '撤销此设备的权限？';

  @override
  String get revokeBody => '该匿名账号将无法读取或修改此列表，收藏列表本身会保留。';

  @override
  String revokeDevice(String suffix) {
    return '撤销设备 …$suffix 的权限';
  }

  @override
  String get anonymousLoss => '卸载应用或清除数据可能导致匿名账号丢失。若失去所有已连接设备，无法通过邮箱或密码恢复。';

  @override
  String get cloudWaiting => '正在等待服务器响应，尚未确认成功或失败。';

  @override
  String get cloudChecking => '正在向云端确认…';

  @override
  String get notice => '提示';

  @override
  String get checkConnection => '检查连接';

  @override
  String get lastConfirmedList => '这是最近确认的列表，正在检查服务器最新状态。';

  @override
  String get favoritesLimitTitle => '收藏数量已达上限';

  @override
  String get favoritesLimitHelp => '最多可保存二十个地区，请先删除已有地区。';

  @override
  String get manageFavorites => '管理收藏';

  @override
  String get removeFavorite => '取消收藏';

  @override
  String get addFavorite => '加入收藏';

  @override
  String savedCount(String count) {
    return '已保存地区 $count / 20';
  }

  @override
  String get favoritesHelp => '搜索地区并点击爱心加入收藏。';

  @override
  String get unknownRegion => '此版本中未找到该地区，可从列表中删除。';

  @override
  String get addRegion => '添加地区';

  @override
  String get combinedSource =>
      '空气质量：Open-Meteo · CAMS / 气温：Open-Meteo · CC BY 4.0';

  @override
  String get version => '版本 1.3.1 · 地区空气质量';

  @override
  String get aboutAir => '空气质量：Open-Meteo · CAMS\n模型估算值，并非观测值';

  @override
  String get aboutWeather => '当前天气与七天预报：Open-Meteo\n数据许可：CC BY 4.0';

  @override
  String get language => '语言';

  @override
  String get chooseLanguage => '请选择语言';

  @override
  String get changeLanguageLater => '之后可随时在设置中更改。';

  @override
  String get continueButton => '继续';

  @override
  String get saveLanguage => '保存语言';

  @override
  String get preferencesFailed => '无法保存设置，请重试。原设置会保留。';

  @override
  String get unsupportedLanguage => '不支持该语言设置，请选择韩语、英语或简体中文。';

  @override
  String get skipSync => '稍后设置同步';

  @override
  String get skipSyncHelp => '现在即可查询空气和天气数据，稍后可在设置中连接同步。';

  @override
  String get modelManagement => '离线语言模型';

  @override
  String get modelHelp => '模型用于离线翻译说明，获取最新空气与天气数据仍需联网。';

  @override
  String get modelSize => '预计约 30 MB · 实际大小取决于模型版本';

  @override
  String get englishSource => '英文原文 · 无需单独下载模型';

  @override
  String get modelChecking => '正在检查安装状态…';

  @override
  String get modelAbsent => '未安装';

  @override
  String get modelInstalled => '已安装 · 可离线翻译';

  @override
  String get modelDownloading => '正在等待 Wi-Fi 或下载…';

  @override
  String get modelProgressHelp => '下载完成后将检查安装状态，离开此页面不会停止操作。';

  @override
  String get modelDeleting => '正在删除…';

  @override
  String get modelFailed => '无法完成模型操作';

  @override
  String get modelFailureHelp => '请检查 Wi-Fi 及设备空间后重试。原数据和界面文字仍可使用。';

  @override
  String get download => '下载';

  @override
  String get delete => '删除';

  @override
  String get deleteModelTitle => '删除该语言模型？';

  @override
  String get deleteModelHelp => '该语言的 AI 翻译缓存也会清除，菜单和收藏不变。再次翻译需重新下载模型。';

  @override
  String get refreshModels => '刷新安装状态';

  @override
  String get guidance => '当前情况说明';

  @override
  String get translating => '正在设备上翻译…';

  @override
  String get translationMissing => '缺少该语言模型，正在显示英文原文。';

  @override
  String get translationFailed => '翻译失败，英文原文与原数据会保留。';

  @override
  String get translationUnsupported => '不支持该翻译语言，正在显示英文原文。';

  @override
  String get translateGoogle => '使用 Google 翻译';

  @override
  String get viewOriginal => '查看英文原文';

  @override
  String get automaticTranslation => 'Google Translate 自动翻译 · 可能存在错误。';

  @override
  String get translationSource => '英文原文';

  @override
  String get translationInfo => '说明使用设备内的 Google ML Kit 翻译，数值、单位和时间不参与翻译。';

  @override
  String get translationDisclaimer =>
      '翻译由 Google Translate 提供。Google 不对翻译的准确性、可靠性、适销性、特定用途适用性或不侵权作出任何明示或暗示保证。';

  @override
  String get translationPrivacy => '说明不会发送到翻译服务器，模型下载需要网络连接。';

  @override
  String get monday => '周一';

  @override
  String get tuesday => '周二';

  @override
  String get wednesday => '周三';

  @override
  String get thursday => '周四';

  @override
  String get friday => '周五';

  @override
  String get saturday => '周六';

  @override
  String get sunday => '周日';
}
