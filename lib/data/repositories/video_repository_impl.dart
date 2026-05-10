import 'dart:async';
import '../../domain/entities/site_entity.dart';
import '../../domain/entities/video_entity.dart';
import '../../domain/repositories/video_repository.dart';
import '../../domain/repositories/site_repository.dart';
import '../datasources/remote/cms_remote_datasource.dart';
import '../models/mappers/video_mapper.dart';

/// 视频仓库实现
class VideoRepositoryImpl implements VideoRepository {
  final CmsRemoteDataSource _remoteDataSource;
  final SiteRepository _siteRepository;

  VideoRepositoryImpl({
    required CmsRemoteDataSource remoteDataSource,
    required SiteRepository siteRepository,
  })  : _remoteDataSource = remoteDataSource,
        _siteRepository = siteRepository;

  @override
  Future<List<VideoEntity>> search({
    required String query,
    required String sourceKey,
    int page = 1,
  }) async {
    final sites = await _siteRepository.getSites();
    final site = sites.firstWhere(
      (s) => s.key == sourceKey,
      orElse: () => throw Exception('Site not found: $sourceKey'),
    );

    final dtos = await _remoteDataSource.search(
      apiUrl: site.api,
      query: query,
      page: page,
    );

    return dtos
        .map((dto) => VideoMapper.toEntity(dto, site.key, site.name))
        .where((entity) => entity.playGroups.isNotEmpty)
        .toList();
  }

  @override
  Future<List<VideoEntity>> searchAll({
    required String query,
    List<String>? sourceKeys,
  }) async {
    final sites = await _siteRepository.getSites();
    final activeSites = sites
        .where((s) => !s.disabled && (sourceKeys == null || sourceKeys.contains(s.key)))
        .toList();

    if (activeSites.isEmpty) return [];

    final results = await Future.wait(
      activeSites.map((site) async {
        try {
          final dtos = await _remoteDataSource.search(
            apiUrl: site.api,
            query: query,
            page: 1,
          );
          return dtos.map((dto) => VideoMapper.toEntity(dto, site.key, site.name)).toList();
        } catch (e) {
          return <VideoEntity>[];
        }
      }),
    );

    return results.expand((x) => x).where((v) => v.playGroups.isNotEmpty).toList();
  }

  @override
  Stream<List<VideoEntity>> searchAllStream({
    required String query,
    List<String>? sourceKeys,
  }) async* {
    final sites = await _siteRepository.getSites();
    final activeSites = sites
        .where((s) => !s.disabled && (sourceKeys == null || sourceKeys.contains(s.key)))
        .toList();

    if (activeSites.isEmpty) {
      yield [];
      return;
    }

    // 使用 StreamController 正确管理流式输出
    final controller = StreamController<List<VideoEntity>>();
    final allResults = <VideoEntity>[];
    int completedCount = 0;
    final totalSites = activeSites.length;

    // 为每个站点创建异步搜索任务
    for (final site in activeSites) {
      _searchSite(site, query).then((siteResults) {
        if (siteResults.isNotEmpty) {
          allResults.addAll(siteResults);
          // 每次有新结果时，向流中发送累积的数据
          controller.add(List.from(allResults));
        }
        completedCount++;
        // 所有站点完成后关闭流
        if (completedCount == totalSites) {
          controller.close();
        }
      }).catchError((_) {
        completedCount++;
        if (completedCount == totalSites) {
          controller.close();
        }
      });
    }

    // yield* 将 controller 的流传递给调用者
    yield* controller.stream;
  }

  Future<List<VideoEntity>> _searchSite(SiteEntity site, String query) async {
    try {
      final dtos = await _remoteDataSource.search(
        apiUrl: site.api,
        query: query,
        page: 1,
      );
      return dtos
          .map((dto) => VideoMapper.toEntity(dto, site.key, site.name))
          .where((entity) => entity.playGroups.isNotEmpty)
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<VideoEntity?> getDetail({
    required String id,
    required String sourceKey,
  }) async {
    final sites = await _siteRepository.getSites();
    final site = sites.firstWhere(
      (s) => s.key == sourceKey,
      orElse: () => throw Exception('Site not found: $sourceKey'),
    );

    final dto = await _remoteDataSource.getDetail(
      apiUrl: site.api,
      id: id,
    );

    if (dto == null) return null;

    final entity = VideoMapper.toEntity(dto, site.key, site.name);
    return entity.playGroups.isNotEmpty ? entity : null;
  }
}
