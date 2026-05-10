import '../entities/video_entity.dart';

/// 视频仓库接口
abstract class VideoRepository {
  /// 搜索单个站点
  Future<List<VideoEntity>> search({
    required String query,
    required String sourceKey,
    int page = 1,
  });

  /// 搜索所有站点
  Future<List<VideoEntity>> searchAll({
    required String query,
    List<String>? sourceKeys,
  });

  /// 流式搜索（实时返回结果）
  Stream<List<VideoEntity>> searchAllStream({
    required String query,
    List<String>? sourceKeys,
  });

  /// 获取视频详情
  Future<VideoEntity?> getDetail({
    required String id,
    required String sourceKey,
  });
}
