import 'package:dio/dio.dart';
import '../../domain/entities/live_entity.dart';
import '../../domain/repositories/live_repository.dart';

/// 直播源仓库实现
class LiveRepositoryImpl implements LiveRepository {
  final Dio _dio;

  LiveRepositoryImpl({
    Dio? dio,
  }) : _dio = dio ?? Dio();

  @override
  Future<List<LiveSourceEntity>> getSources() async {
    // 从本地存储读取直播源配置
    // 简化实现，返回默认源
    return [
      const LiveSourceEntity(
        id: 'default',
        name: 'Default Source',
        url: '',
        type: 'remote',
        enabled: true,
      ),
    ];
  }

  @override
  Future<void> saveSources(List<LiveSourceEntity> sources) async {
    // 保存直播源列表到本地存储
    // 简化实现
  }

  @override
  Future<List<LiveChannelEntity>> parseM3U(String content) async {
    final channels = <LiveChannelEntity>[];
    final lines = content.split('\n');

    String? currentName;
    String? currentLogo;
    String? currentGroup;

    for (final line in lines) {
      final trimmedLine = line.trim();

      if (trimmedLine.startsWith('#EXTINF:')) {
        // 解析 EXTINF 行
        currentName = _extractChannelName(trimmedLine);
        currentLogo = _extractLogo(trimmedLine);
        currentGroup = _extractGroup(trimmedLine);
      } else if (trimmedLine.isNotEmpty && !trimmedLine.startsWith('#') && currentName != null) {
        // 这是 URL 行
        channels.add(LiveChannelEntity(
          name: currentName,
          urls: [trimmedLine],
          logo: currentLogo,
          group: currentGroup,
        ));
        currentName = null;
        currentLogo = null;
        currentGroup = null;
      }
    }

    return channels;
  }

  @override
  Future<List<LiveChannelEntity>> fetchChannels(String url) async {
    try {
      final response = await _dio.get(url);
      final content = response.data as String;
      return await parseM3U(content);
    } catch (e) {
      throw Exception('Failed to fetch channels: $e');
    }
  }

  String? _extractChannelName(String line) {
    final parts = line.split(',');
    if (parts.length > 1) {
      return parts.last.trim();
    }
    return null;
  }

  String? _extractLogo(String line) {
    final logoMatch = RegExp(r'tvg-logo="([^"]*)"').firstMatch(line);
    return logoMatch?.group(1);
  }

  String? _extractGroup(String line) {
    final groupMatch = RegExp(r'group-title="([^"]*)"').firstMatch(line);
    return groupMatch?.group(1);
  }
}
