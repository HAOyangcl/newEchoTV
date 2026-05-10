import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/movie.dart';
import '../data/repositories/douban_repository_impl.dart';
import '../data/repositories/config_repository_impl.dart';
import '../data/datasources/remote/douban_remote_datasource.dart';
import '../data/datasources/local/douban_cache_datasource.dart';
import '../data/datasources/local/prefs_local_datasource.dart';
import 'douban_service.dart';

/// 带缓存的豆瓣服务 Provider
/// 优先从缓存读取，缓存过期后在后台静默更新
final cachedDoubanServiceProvider = Provider<CachedDoubanService>((ref) {
  return CachedDoubanService(ref);
});

/// 带缓存的豆瓣服务
/// 实现"缓存优先，网络兜底"的策略
class CachedDoubanService {
  final Ref _ref;
  DoubanRepositoryImpl? _repository;
  bool _initializing = false;

  CachedDoubanService(this._ref);

  /// 懒加载 Repository（带缓存）
  Future<DoubanRepositoryImpl> _getRepository() async {
    debugPrint('🔧 CachedDoubanService._getRepository - 开始初始化');
    if (_repository != null) {
      debugPrint('✅ CachedDoubanService._getRepository - 返回缓存的 Repository');
      return _repository!;
    }
    if (_initializing) {
      debugPrint('⏳ CachedDoubanService._getRepository - 正在初始化，等待...');
      // 等待初始化完成
      while (_initializing && _repository == null) {
        await Future.delayed(const Duration(milliseconds: 50));
      }
      debugPrint('✅ CachedDoubanService._getRepository - 等待完成');
      return _repository!;
    }

    _initializing = true;
    debugPrint('🔧 CachedDoubanService._getRepository - 开始创建 Repository');
    try {
      debugPrint('  - 创建 PrefsLocalDataSource');
      final prefsDataSource = await PrefsLocalDataSource.create();
      debugPrint('  - 创建 DoubanRemoteDataSource');
      final remoteDataSource = DoubanRemoteDataSource(null);
      debugPrint('  - 创建 DoubanCacheDataSource');
      final cacheDataSource = await DoubanCacheDataSource.create();

      debugPrint('  - 创建 DoubanRepositoryImpl');
      _repository = DoubanRepositoryImpl(
        remoteDataSource: remoteDataSource,
        configRepository: ConfigRepositoryImpl(prefsDataSource),
        cacheDataSource: cacheDataSource,
      );
      debugPrint('✅ CachedDoubanService._getRepository - Repository 创建成功');
      return _repository!;
    } catch (e, stackTrace) {
      debugPrint('❌ CachedDoubanService._getRepository 失败: $e');
      debugPrint('堆栈: $stackTrace');
      rethrow;
    } finally {
      _initializing = false;
      debugPrint(' CachedDoubanService._getRepository - 初始化标志已重置');
    }
  }

  /// 获取列表（带缓存）
  /// 立即返回缓存数据（如果有），然后在后台检查是否需要更新
  Future<List<DoubanSubject>> getList({
    required String type,
    String tag = '热门',
    int count = 20,
  }) async {
    try {
      debugPrint('🎬 CachedDoubanService.getList - type: $type, tag: $tag, count: $count');
      final repository = await _getRepository();
      final entities = await repository.getList(type: type, tag: tag, count: count);
      debugPrint('✅ CachedDoubanService.getList - 获取到 ${entities.length} 条数据');
      return entities.map((e) => DoubanSubject(
        id: e.id,
        title: e.title,
        rate: e.rate,
        cover: e.cover,
        year: e.year,
        url: e.url,
      )).toList();
    } catch (e, stackTrace) {
      debugPrint('❌ CachedDoubanService.getList 失败: $e');
      debugPrint('堆栈: $stackTrace');
      // 如果缓存层失败，回退到原始服务
      try {
        debugPrint('🔄 回退到原始 DoubanService.getList');
        final service = _ref.read(doubanServiceProvider);
        final result = await service.getList(type, tag: tag, pageStart: 0);
        debugPrint('✅ 回退成功 - 获取到 ${result.length} 条数据');
        return result;
      } catch (e2, stackTrace2) {
        debugPrint('❌ 回退也失败: $e2');
        debugPrint('堆栈: $stackTrace2');
        return []; // 返回空列表而不是重新抛出异常
      }
    }
  }

  /// 获取 Rexxar 列表（带缓存）
  Future<List<DoubanSubject>> getRexxarList({
    required String kind,
    required String category,
    required String type,
    int count = 20,
  }) async {
    try {
      debugPrint('🎬 CachedDoubanService.getRexxarList - kind: $kind, category: $category, type: $type, count: $count');
      final repository = await _getRepository();
      final entities = await repository.getRexxarList(
        kind: kind,
        category: category,
        type: type,
        count: count,
      );
      debugPrint('✅ CachedDoubanService.getRexxarList - 获取到 ${entities.length} 条数据');
      return entities.map((e) => DoubanSubject(
        id: e.id,
        title: e.title,
        rate: e.rate,
        cover: e.cover,
        year: e.year,
        url: e.url,
      )).toList();
    } catch (e, stackTrace) {
      debugPrint('❌ CachedDoubanService.getRexxarList 失败: $e');
      debugPrint('堆栈: $stackTrace');
      // 如果缓存层失败，回退到原始服务
      try {
        debugPrint('🔄 回退到原始 DoubanService.getRexxarList');
        final service = _ref.read(doubanServiceProvider);
        final result = await service.getRexxarList(kind, category, type, count: count);
        debugPrint('✅ 回退成功 - 获取到 ${result.length} 条数据');
        return result;
      } catch (e2, stackTrace2) {
        debugPrint(' 回退也失败: $e2');
        debugPrint('堆栈: $stackTrace2');
        rethrow; // 重新抛出异常，让上层处理
      }
    }
  }

  /// 获取推荐列表（带缓存）
  /// 使用完整的 DoubanService.getRecommendList API 支持多级筛选
  Future<List<DoubanSubject>> getRecommendList(
    String kind,
    Map<String, String> filters, {
    int pageStart = 0,
  }) async {
    try {
      debugPrint('🎬 CachedDoubanService.getRecommendList - kind: $kind, filters: $filters');
      
      // 直接调用原始的 DoubanService.getRecommendList
      // 因为该 API 支持完整的筛选参数（类型、地区、年代、排序）
      debugPrint('🔄 调用 DoubanService.getRecommendList 支持完整筛选');
      final service = _ref.read(doubanServiceProvider);
      final result = await service.getRecommendList(kind, filters, pageStart: pageStart);
      debugPrint('✅ CachedDoubanService.getRecommendList - 获取到 ${result.length} 条数据');
      return result;
    } catch (e, stackTrace) {
      debugPrint('❌ CachedDoubanService.getRecommendList 失败: $e');
      debugPrint('堆栈: $stackTrace');
      return []; // 返回空列表而不是重新抛出异常
    }
  }

  /// 获取详情（带缓存）
  Future<DoubanSubject?> getDetail(String id) async {
    try {
      final repository = await _getRepository();
      final entity = await repository.getDetail(id);
      if (entity == null) return null;
      return DoubanSubject(
        id: entity.id,
        title: entity.title,
        rate: entity.rate,
        cover: entity.cover,
        year: entity.year,
        url: entity.url,
      );
    } catch (e) {
      // 如果缓存层失败，回退到原始服务
      final service = _ref.read(doubanServiceProvider);
      return service.getDetail(id);
    }
  }
}
