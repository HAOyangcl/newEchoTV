import '../entities/live_entity.dart';

/// 直播源仓库接口
abstract class LiveRepository {
  /// 获取所有直播源
  Future<List<LiveSourceEntity>> getSources();

  /// 保存直播源列表
  Future<void> saveSources(List<LiveSourceEntity> sources);

  /// 解析 M3U 内容为频道列表
  Future<List<LiveChannelEntity>> parseM3U(String content);

  /// 从 URL 获取直播频道
  Future<List<LiveChannelEntity>> fetchChannels(String url);
}
