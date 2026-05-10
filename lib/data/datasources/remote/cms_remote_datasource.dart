import 'dart:convert';
import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../models/video_dto.dart';

/// CMS 远程数据源（负责 HTTP 请求）
class CmsRemoteDataSource {
  final Dio _dio;

  CmsRemoteDataSource(Dio? dio) : _dio = dio ?? DioClient.createCmsClient();

  /// 搜索视频
  Future<List<VideoDto>> search({
    required String apiUrl,
    required String query,
    int page = 1,
  }) async {
    try {
      final url = '$apiUrl?ac=videolist&wd=${Uri.encodeComponent(query)}&pg=$page';
      final response = await _dio.get(url);

      if (response.data == null) return [];

      final data = _parseResponse(response.data);
      final listData = data['list'];

      if (listData == null) return [];

      final List list = _parseList(listData);
      return list.map((item) => VideoDto.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  /// 获取视频详情
  Future<VideoDto?> getDetail({
    required String apiUrl,
    required String id,
  }) async {
    try {
      final url = '$apiUrl?ac=videolist&ids=$id';
      final response = await _dio.get(url);

      if (response.data == null) return null;

      final data = _parseResponse(response.data);
      final listData = data['list'];

      if (listData == null) return null;

      final List list = _parseList(listData);
      if (list.isEmpty) return null;

      return VideoDto.fromJson(list[0]);
    } catch (e) {
      return null;
    }
  }

  /// 解析响应数据（兼容 String/Map 类型）
  Map<String, dynamic> _parseResponse(dynamic data) {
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

  /// 解析列表数据（兼容 String/List 类型）
  List _parseList(dynamic listData) {
    if (listData is String) {
      try {
        final decoded = jsonDecode(listData);
        return decoded is List ? decoded : [];
      } catch (e) {
        return [];
      }
    } else if (listData is List) {
      return listData;
    }
    return [];
  }
}
