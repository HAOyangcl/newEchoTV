import 'package:flutter/foundation.dart';
import '../../domain/entities/douban_entity.dart';
import '../../domain/repositories/douban_repository.dart';
import '../../domain/repositories/config_repository.dart';
import '../datasources/remote/douban_remote_datasource.dart';
import '../datasources/local/douban_cache_datasource.dart';
import '../models/mappers/douban_mapper.dart';

/// 豆瓣仓库实现（带 SharedPreferences 缓存）
class DoubanRepositoryImpl implements DoubanRepository {
  final DoubanRemoteDataSource _remoteDataSource;
  final ConfigRepository _configRepository;
  final DoubanCacheDataSource _cacheDataSource;

  DoubanRepositoryImpl({
    required DoubanRemoteDataSource remoteDataSource,
    required ConfigRepository configRepository,
    required DoubanCacheDataSource cacheDataSource,
  })  : _remoteDataSource = remoteDataSource,
        _configRepository = configRepository,
        _cacheDataSource = cacheDataSource;

  Future<String> _getBaseUrl() async {
    final proxyType = await _configRepository.getDoubanProxyType();
    switch (proxyType) {
      case 'tencent-cmlius':
        // 注意：使用 'm' 子域名而不是 'movie'，原始服务也是用 'm'
        return 'https://m.douban.cmliussss.net';
      case 'direct':
        return 'https://m.douban.com';
      default:
        return 'https://m.douban.cmliussss.net';
    }
  }

  @override
  Future<DoubanEntity?> getDetail(String id) async {
    // 1. 先查询本地缓存
    final cached = _cacheDataSource.getDetailCache(id);
    if (cached != null) {
      return cached;
    }

    // 2. 缓存不存在或已过期，发起网络请求
    final baseUrl = await _getBaseUrl();
    final dto = await _remoteDataSource.getDetail(id, baseUrl);
    if (dto == null) return null;

    final entity = DoubanMapper.toEntity(dto);

    // 3. 存入缓存
    await _cacheDataSource.saveDetailCache(id, entity);

    return entity;
  }

  @override
  Future<List<DoubanEntity>> getList({
    required String type,
    String tag = '热门',
    int count = 20,
  }) async {
    // 1. 尝试从缓存获取列表
    final cachedList = _cacheDataSource.getListCache(type: type, tag: tag);
    if (cachedList != null && cachedList.isNotEmpty) {
      // 检查缓存数据是否有效（图片URL不应为空）
      final hasValidCover = cachedList.any((item) => item.cover.isNotEmpty);
      if (hasValidCover) {
        return cachedList.take(count).toList();
      } else {
        debugPrint(' DoubanRepositoryImpl.getList - 缓存数据无效（图片URL为空），重新获取');
      }
    }

    // 2. 缓存不存在或无效，发起网络请求
    final baseUrl = await _getBaseUrl();
    final dtos = await _remoteDataSource.getList(
      type: type,
      tag: tag,
      count: count,
      baseUrl: baseUrl,
    );
    final entities = dtos.map(DoubanMapper.toEntity).toList();

    // 3. 存入缓存
    await _cacheDataSource.saveListCache(
      type: type,
      tag: tag,
      entities: entities,
    );

    return entities;
  }

  @override
  Future<List<DoubanEntity>> getRexxarList({
    required String kind,
    required String category,
    required String type,
    int count = 20,
  }) async {
    debugPrint(' DoubanRepositoryImpl.getRexxarList - kind: $kind, category: $category, type: $type');
    // 1. 尝试从缓存获取（使用 kind_category_type 作为缓存键）
    final cachedList = _cacheDataSource.getListCache(type: kind, tag: '${category}_$type');
    if (cachedList != null && cachedList.isNotEmpty) {
      // 检查缓存数据是否有效（图片URL不应为空）
      final hasValidCover = cachedList.any((item) => item.cover.isNotEmpty);
      if (hasValidCover) {
        debugPrint('✅ DoubanRepositoryImpl.getRexxarList - 从缓存获取 ${cachedList.length} 条数据');
        return cachedList.take(count).toList();
      } else {
        debugPrint('️ DoubanRepositoryImpl.getRexxarList - 缓存数据无效（图片URL为空），重新获取');
      }
    }

    // 2. 缓存不存在，发起网络请求（使用正确的 Rexxar API）
    debugPrint('🌐 DoubanRepositoryImpl.getRexxarList - 发起网络请求');
    final baseUrl = await _getBaseUrl();
    final dtos = await _remoteDataSource.getRexxarList(
      kind: kind,
      category: category,
      type: type,
      count: count,
      baseUrl: baseUrl,
    );
    final entities = dtos.map(DoubanMapper.toEntity).toList();
    debugPrint('✅ DoubanRepositoryImpl.getRexxarList - 获取到 ${entities.length} 条数据');

    // 3. 存入缓存
    await _cacheDataSource.saveListCache(
      type: kind,
      tag: '${category}_$type',
      entities: entities,
    );

    return entities;
  }

  @override
  Future<List<DoubanEntity>> getRecommendList({
    required String kind,
    Map<String, String>? filters,
  }) async {
    // 如果有过滤条件，使用原始的 DoubanService 的 getRecommendList API
    // 该 API 支持完整的筛选参数（类型、地区、年代、排序）
    if (filters != null && filters.isNotEmpty) {
      debugPrint(' DoubanRepositoryImpl.getRecommendList - 使用过滤器: $filters');
      
      // 由于需要调用原始的 DoubanService，我们通过 fallback 机制实现
      // 但首先检查缓存
      final cacheKey = '$kind${filters.entries.map((e) => '${e.key}=${e.value}').join('_')}';
      final cachedList = _cacheDataSource.getListCache(type: kind, tag: cacheKey);
      if (cachedList != null && cachedList.isNotEmpty) {
        final hasValidCover = cachedList.any((item) => item.cover.isNotEmpty);
        if (hasValidCover) {
          debugPrint('✅ DoubanRepositoryImpl.getRecommendList - 从缓存获取 ${cachedList.length} 条数据');
          return cachedList;
        }
      }
      
      // 缓存未命中，需要调用原始 API
      // 注意：这里需要调用 DoubanService.getRecommendList，但由于架构限制
      // 我们在这里使用简化的 Rexxar API，完整的筛选在服务层处理
      debugPrint('⚠️ DoubanRepositoryImpl.getRecommendList - 当前实现使用 Rexxar API，建议直接调用 DoubanService');
      
      // 根据过滤器构建 Rexxar 查询参数
      String category = '热门';
      String type = '全部';
      
      // 处理格式过滤（如电视剧、电影）
      if (filters.containsKey('format')) {
        final format = filters['format']!;
        if (format == '电视剧') {
          type = 'tv';
        } else if (format == '综艺') {
          type = 'show';
        } else if (format == '电影') {
          type = 'movie';
        }
      }
      
      // 处理分类过滤
      if (filters.containsKey('category')) {
        category = filters['category']!;
      }
      
      return getRexxarList(
        kind: kind,
        category: category,
        type: type,
      );
    }
    
    // 没有过滤器时，返回热门列表
    return getList(type: kind, tag: '热门');
  }

  @override
  Future<List<DoubanEntity>> search(String query) async {
    final baseUrl = await _getBaseUrl();
    final dtos = await _remoteDataSource.search(query, baseUrl);
    return dtos.map(DoubanMapper.toEntity).toList();
  }
}
