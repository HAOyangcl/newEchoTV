import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/network/dio_client.dart';
import '../../models/douban_dto.dart';

/// 豆瓣远程数据源
class DoubanRemoteDataSource {
  final Dio _dio;

  DoubanRemoteDataSource(Dio? dio) : _dio = dio ?? DioClient.createDoubanClient();

  /// 获取详情
  Future<DoubanDto?> getDetail(String id, String baseUrl) async {
    try {
      // 先尝试 movie，失败再试 tv
      final urls = [
        '$baseUrl/rexxar/api/v2/movie/$id',
        '$baseUrl/rexxar/api/v2/tv/$id',
      ];

      for (final url in urls) {
        try {
          final response = await _dio.get(url);
          if (response.data != null) {
            return DoubanDto.fromJson(_parseData(response.data));
          }
        } catch (_) {
          continue;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// 获取 Rexxar 列表
  Future<List<DoubanDto>> getRexxarList({
    required String kind,
    required String category,
    required String type,
    int count = 20,
    required String baseUrl,
  }) async {
    try {
      debugPrint('🌐 DoubanRemoteDataSource.getRexxarList - URL: $baseUrl/rexxar/api/v2/subject/recent_hot/$kind');
      final response = await _dio.get(
        '$baseUrl/rexxar/api/v2/subject/recent_hot/$kind',
        queryParameters: {
          'start': 0,
          'count': count,
          'category': category,
          'type': type,
        },
      );

      if (response.data == null) {
        debugPrint('❌ DoubanRemoteDataSource.getRexxarList - response.data 为空');
        return [];
      }

      final data = _parseData(response.data);
      final items = data['items'] as List? ?? [];
      debugPrint('✅ DoubanRemoteDataSource.getRexxarList - 获取到 ${items.length} 条数据');

      return items.map((item) => DoubanDto.fromJson(item)).toList();
    } catch (e, stackTrace) {
      debugPrint('❌ DoubanRemoteDataSource.getRexxarList 失败: $e');
      debugPrint('堆栈: $stackTrace');
      return [];
    }
  }

  /// 获取列表
  Future<List<DoubanDto>> getList({
    required String type,
    String tag = '热门',
    int count = 20,
    required String baseUrl,
  }) async {
    try {
      debugPrint('🌐 DoubanRemoteDataSource.getList - URL: $baseUrl/rexxar/api/v2/$type/recommend');
      final url = '$baseUrl/rexxar/api/v2/$type/recommend?tag=$tag&count=$count';
      final response = await _dio.get(url);

      if (response.data == null) {
        debugPrint('❌ DoubanRemoteDataSource.getList - response.data 为空');
        return [];
      }

      final data = _parseData(response.data);
      final items = data['items'] as List? ?? [];
      debugPrint('✅ DoubanRemoteDataSource.getList - 获取到 ${items.length} 条数据');

      return items.map((item) => DoubanDto.fromJson(item)).toList();
    } catch (e, stackTrace) {
      debugPrint('❌ DoubanRemoteDataSource.getList 失败: $e');
      debugPrint('堆栈: $stackTrace');
      return [];
    }
  }

  /// 搜索
  Future<List<DoubanDto>> search(String query, String baseUrl) async {
    try {
      final url = '$baseUrl/j/search_subjects?q=${Uri.encodeComponent(query)}';
      final response = await _dio.get(url);

      if (response.data == null) return [];

      final data = _parseData(response.data);
      final subjects = data['subjects'] as List? ?? [];

      return subjects.map((item) => DoubanDto.fromJson(_mapSearchResult(item))).toList();
    } catch (e) {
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

  /// 映射搜索结果格式
  Map<String, dynamic> _mapSearchResult(Map<String, dynamic> item) {
    final subject = item['subject'] as Map<String, dynamic>? ?? {};
    
    // 豆瓣 API 返回的图片 URL 在 pic 对象中，不是 cover 字段
    String coverUrl = '';
    if (subject['pic'] != null) {
      final pic = subject['pic'] as Map<String, dynamic>?;
      coverUrl = pic?['normal']?.toString() ?? pic?['large']?.toString() ?? '';
    } else if (subject['cover'] != null) {
      coverUrl = subject['cover'].toString();
    }
    
    return {
      'id': subject['id']?.toString() ?? '',
      'title': subject['title']?.toString() ?? '',
      'rate': subject['rate']?.toString() ?? '0.0',
      'cover': coverUrl,
      'url': subject['url']?.toString() ?? '',
      'year': subject['year']?.toString(),
    };
  }
}
