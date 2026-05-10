import 'package:dio/dio.dart';
import '../constants/app_constants.dart';

/// Dio 客户端工厂
class DioClient {
  /// 创建默认的 Dio 实例（用于 CMS API）
  static Dio createCmsClient() {
    return Dio(BaseOptions(
      connectTimeout: AppConstants.connectTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      headers: {
        'User-Agent': AppConstants.defaultUserAgent,
        'Accept': 'application/json, text/plain, */*',
      },
    ));
  }

  /// 创建豆瓣 API 的 Dio 实例
  static Dio createDoubanClient() {
    return Dio(BaseOptions(
      connectTimeout: AppConstants.connectTimeout,
      receiveTimeout: AppConstants.receiveTimeout,
      headers: {
        'User-Agent': AppConstants.mobileUserAgent,
        'Referer': 'https://m.douban.com/',
      },
    ));
  }

  /// 创建通用的 Dio 实例
  static Dio create({
    Duration? connectTimeout,
    Duration? receiveTimeout,
    Map<String, dynamic>? headers,
  }) {
    return Dio(BaseOptions(
      connectTimeout: connectTimeout ?? AppConstants.connectTimeout,
      receiveTimeout: receiveTimeout ?? AppConstants.receiveTimeout,
      headers: headers,
    ));
  }
}
