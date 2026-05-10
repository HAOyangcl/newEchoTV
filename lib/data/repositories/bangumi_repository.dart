import 'package:flutter/foundation.dart';
import '../../domain/entities/douban_entity.dart';
import '../datasources/remote/bangumi_remote_datasource.dart';
import '../models/bangumi_dto.dart';

/// Bangumi 仓库实现（用于动漫数据）
class BangumiRepository {
  final BangumiRemoteDataSource _remoteDataSource;

  BangumiRepository({
    required BangumiRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  /// 获取热门动漫列表
  Future<List<DoubanEntity>> getHotAnime({
    required String type, // 'tv' (番剧) 或 'movie' (剧场版)
    int count = 20,
  }) async {
    try {
      debugPrint('🎬 BangumiRepository.getHotAnime - type: $type, count: $count');
      
      final dtos = await _remoteDataSource.getHotAnime(
        type: type,
        limit: count,
      );

      // 转换为 DoubanEntity 格式以保持兼容
      final entities = dtos.map(_convertToEntity).toList();
      debugPrint('✅ BangumiRepository.getHotAnime - 转换后 ${entities.length} 条数据');

      return entities;
    } catch (e, stackTrace) {
      debugPrint('❌ BangumiRepository.getHotAnime 失败: $e');
      debugPrint('堆栈: $stackTrace');
      return [];
    }
  }

  /// 获取详情
  Future<DoubanEntity?> getDetail(String id) async {
    try {
      final dto = await _remoteDataSource.getDetail(id);
      if (dto == null) return null;
      return _convertToEntity(dto);
    } catch (e) {
      debugPrint('❌ BangumiRepository.getDetail 失败: $e');
      return null;
    }
  }

  /// 搜索
  Future<List<DoubanEntity>> search(String query, {int limit = 20}) async {
    try {
      final dtos = await _remoteDataSource.search(query, limit: limit);
      return dtos.map(_convertToEntity).toList();
    } catch (e) {
      debugPrint('❌ BangumiRepository.search 失败: $e');
      return [];
    }
  }

  /// 将 BangumiDto 转换为 DoubanEntity
  DoubanEntity _convertToEntity(BangumiDto dto) {
    return DoubanEntity(
      id: 'bangumi_${dto.id}', // 添加前缀以区分来源
      title: dto.nameCn.isNotEmpty ? dto.nameCn : dto.name,
      rate: dto.score.toStringAsFixed(1),
      cover: dto.image,
      url: dto.url,
      year: dto.year?.toString(),
      desc: dto.summary,
    );
  }
}
