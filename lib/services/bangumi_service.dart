import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/remote/bangumi_remote_datasource.dart';
import '../data/repositories/bangumi_repository.dart';
import '../models/movie.dart';

/// Bangumi 远程数据源 Provider
final bangumiRemoteDataSourceProvider = Provider<BangumiRemoteDataSource>((ref) {
  return BangumiRemoteDataSource(null);
});

/// Bangumi 仓库 Provider
final bangumiRepositoryProvider = Provider<BangumiRepository>((ref) {
  final remoteDataSource = ref.watch(bangumiRemoteDataSourceProvider);
  return BangumiRepository(remoteDataSource: remoteDataSource);
});

/// Bangumi 服务 Provider（简化版，直接调用仓库）
final bangumiServiceProvider = Provider<BangumiService>((ref) {
  final repository = ref.watch(bangumiRepositoryProvider);
  return BangumiService(repository);
});

/// Bangumi 服务类
class BangumiService {
  final BangumiRepository _repository;

  BangumiService(this._repository);

  /// 获取热门番剧
  Future<List<DoubanSubject>> getHotAnime({
    required String type, // 'tv' 或 'movie'
    int count = 20,
    Map<String, String>? filters, // 可选的筛选参数
  }) async {
    debugPrint('🎬 BangumiService.getHotAnime - type: $type, filters: $filters');
    final entities = await _repository.getHotAnime(type: type, count: count);
    
    // TODO: 未来可以根据 filters 进行本地过滤
    // 例如：按地区、年份、类型等过滤
    var result = entities;
    
    if (filters != null && filters.isNotEmpty) {
      debugPrint('🔍 应用筛选器: $filters');
      
      // 按地区过滤
      if (filters['region'] != null && filters['region'] != 'all') {
        final region = filters['region']!;
        debugPrint('🌍 按地区过滤: $region');
        // Bangumi API 返回的数据可能不直接包含地区信息，需要后续增强
      }
      
      // 按年份过滤
      if (filters['year'] != null && filters['year'] != 'all') {
        final year = filters['year']!;
        debugPrint('📅 按年份过滤: $year');
        result = result.where((e) => e.year == year).toList();
      }
      
      // 按类型过滤
      if (filters['type'] != null && filters['type'] != 'all') {
        final typeFilter = filters['type']!;
        debugPrint('🎭 按类型过滤: $typeFilter');
        // 需要根据 description 或 tags 进行过滤
      }
    }
    
    debugPrint('✅ BangumiService.getHotAnime - 返回 ${result.length} 条数据');
    
    return result.map((e) => DoubanSubject(
      id: e.id,
      title: e.title,
      rate: e.rate,
      cover: e.cover,
      year: e.year,
      url: e.url,
      description: e.desc,
    )).toList();
  }

  /// 获取详情
  Future<DoubanSubject?> getDetail(String id) async {
    // 移除 bangumi_ 前缀
    final cleanId = id.startsWith('bangumi_') ? id.substring(8) : id;
    final entity = await _repository.getDetail(cleanId);
    if (entity == null) return null;
    
    return DoubanSubject(
      id: entity.id,
      title: entity.title,
      rate: entity.rate,
      cover: entity.cover,
      year: entity.year,
      url: entity.url,
      description: entity.desc,
    );
  }

  /// 搜索
  Future<List<DoubanSubject>> search(String query, {int limit = 20}) async {
    final entities = await _repository.search(query, limit: limit);
    return entities.map((e) => DoubanSubject(
      id: e.id,
      title: e.title,
      rate: e.rate,
      cover: e.cover,
      year: e.year,
      url: e.url,
      description: e.desc,
    )).toList();
  }
}
