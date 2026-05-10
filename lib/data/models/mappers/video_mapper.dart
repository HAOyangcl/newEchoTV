import '../../../domain/entities/video_entity.dart';
import '../video_dto.dart';

/// 视频 Mapper（DTO ↔ Entity 转换）
class VideoMapper {
  /// 将 DTO 转换为 Entity
  static VideoEntity toEntity(
    VideoDto dto,
    String sourceKey,
    String sourceName,
  ) {
    return VideoEntity(
      id: dto.vodId,
      title: dto.vodName.trim(),
      poster: dto.vodPic,
      playGroups: _parsePlayGroups(dto.vodPlayFrom, dto.vodPlayUrl),
      sourceKey: sourceKey,
      sourceName: sourceName,
      year: dto.vodYear,
      desc: dto.vodContent?.replaceAll(RegExp(r'<[^>]*>'), '').trim(),
      typeName: dto.typeName,
    );
  }

  /// 解析播放组（CMS 标准格式：$$$ 分隔多线路，# 分隔集数，$ 分隔标题和URL）
  static List<PlayGroupEntity> _parsePlayGroups(String from, String url) {
    if (from.isEmpty || url.isEmpty) return [];

    final froms = from.split('\$\$\$');
    final urlsGroups = url.split('\$\$\$');
    final groups = <PlayGroupEntity>[];

    for (int i = 0; i < froms.length; i++) {
      if (i >= urlsGroups.length) break;

      final episodes = urlsGroups[i].split('#');
      final titles = <String>[];
      final urls = <String>[];

      for (var ep in episodes) {
        final parts = ep.split('\$');
        if (parts.length == 2) {
          titles.add(parts[0].trim());
          urls.add(parts[1].trim());
        } else if (parts.length == 1 && parts[0].isNotEmpty) {
          titles.add('正片');
          urls.add(parts[0].trim());
        }
      }

      if (urls.isNotEmpty) {
        groups.add(PlayGroupEntity(
          name: froms[i],
          urls: urls,
          titles: titles,
        ));
      }
    }

    // 选取最长的播放组
    if (groups.isNotEmpty) {
      groups.sort((a, b) => b.urls.length.compareTo(a.urls.length));
      return [groups.first];
    }

    return groups;
  }
}
