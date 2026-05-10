/// 应用常量定义
class AppConstants {
  // 网络超时配置
  static const Duration connectTimeout = Duration(seconds: 12);
  static const Duration receiveTimeout = Duration(seconds: 20);

  // 分页配置
  static const int defaultPageSize = 20;
  static const int maxSearchPages = 3;

  // 豆瓣 API 配置
  static const String doubanBaseDirect = 'https://movie.douban.com';
  static const String doubanBaseTencent = 'https://movie.douban.cmliussss.net';

  // 用户代理
  static const String defaultUserAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36';
  static const String mobileUserAgent =
      'Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.0 Mobile/15E148 Safari/604.1';

  // 订阅更新间隔（小时）
  static const int subscriptionUpdateIntervalHours = 24;

  // 缓冲超时检测（毫秒）
  static const int bufferTimeoutMs = 15000;
}
