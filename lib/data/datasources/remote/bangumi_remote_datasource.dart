import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/network/dio_client.dart';
import '../../models/bangumi_dto.dart';

/// Bangumi 远程数据源
class BangumiRemoteDataSource {
  final Dio _dio;
  static const String baseUrl = 'https://api.bgm.tv/v0';

  BangumiRemoteDataSource(Dio? dio) : _dio = dio ?? DioClient.createDoubanClient();

  /// 获取热门番剧列表
  Future<List<BangumiDto>> getHotAnime({
    required String type, // 'tv' (番剧) 或 'movie' (剧场版)
    int limit = 20,
  }) async {
    try {
      debugPrint('🌐 BangumiRemoteDataSource.getHotAnime - type: $type, limit: $limit');
      
      // Bangumi API v0: 使用 POST /search/subjects 接口
      // 注意：Bangumi API v0 的搜索接口需要使用 POST 方法
      final Map<String, dynamic> requestBody = {
        'keyword': '',
        'sort': 'rank',
        'filter': {
          'type': [type == 'tv' ? 2 : 1], // 2=TV, 1=Movie
        },
      };
      
      debugPrint(' BangumiRemoteDataSource.getHotAnime - 请求体: $requestBody');
      
      final response = await _dio.post(
        '$baseUrl/search/subjects',
        data: requestBody,
        options: Options(
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36',
          },
        ),
      );

      if (response.data == null) {
        debugPrint('❌ BangumiRemoteDataSource.getHotAnime - response.data 为空');
        return [];
      }

      final data = _parseData(response.data);
      final List items = data['data'] as List? ?? [];
      debugPrint('✅ BangumiRemoteDataSource.getHotAnime - 获取到 ${items.length} 条数据');

      return items.map((item) => BangumiDto.fromJson(item)).toList();
    } catch (e, stackTrace) {
      debugPrint('❌ BangumiRemoteDataSource.getHotAnime 失败: $e');
      debugPrint('堆栈: $stackTrace');
      return [];
    }
  }

  /// 获取详情
  Future<BangumiDto?> getDetail(String id) async {
    try {
      debugPrint('🌐 BangumiRemoteDataSource.getDetail - id: $id');
      
      final response = await _dio.get(
        '$baseUrl/subjects/$id',
        options: Options(
          headers: {
            'Accept': 'application/json',
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36',
          },
        ),
      );

      if (response.data == null) return null;

      final data = _parseData(response.data);
      return BangumiDto.fromJson(data);
    } catch (e) {
      debugPrint('❌ BangumiRemoteDataSource.getDetail 失败: $e');
      return null;
    }
  }

  /// 搜索
  Future<List<BangumiDto>> search(String query, {int limit = 20}) async {
    try {
      debugPrint('🌐 BangumiRemoteDataSource.search - query: $query');
      
      final response = await _dio.get(
        '$baseUrl/search/subjects',
        queryParameters: {
          'keyword': query,
          'limit': limit,
        },
        options: Options(
          headers: {
            'Accept': 'application/json',
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/147.0.0.0 Safari/537.36',
          },
        ),
      );

      if (response.data == null) return [];

      final data = _parseData(response.data);
      final List items = data['data'] as List? ?? [];

      return items.map((item) => BangumiDto.fromJson(item)).toList();
    } catch (e) {
      debugPrint('❌ BangumiRemoteDataSource.search 失败: $e');
      return [];
    }
  }

  /// 解析数据（兼容 String/Map）
  Map<String, dynamic> _parseData(dynamic data) {
    if (data is String) {
      try {
        return jsonDecode(data);
      } catch (e) {
        return {};
      }
    } else if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return {};
  }
}
