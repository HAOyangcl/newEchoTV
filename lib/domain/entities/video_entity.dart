/// 视频实体（领域层核心对象）
class VideoEntity {
  final String id;
  final String title;
  final String poster;
  final List<PlayGroupEntity> playGroups;
  final String sourceKey;
  final String sourceName;
  final String? year;
  final String? desc;
  final String? typeName;

  const VideoEntity({
    required this.id,
    required this.title,
    required this.poster,
    required this.playGroups,
    required this.sourceKey,
    required this.sourceName,
    this.year,
    this.desc,
    this.typeName,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VideoEntity && other.id == id && other.sourceKey == sourceKey;
  }

  @override
  int get hashCode => Object.hash(id, sourceKey);
}

/// 播放组实体（线路/集数）
class PlayGroupEntity {
  final String name;
  final List<String> urls;
  final List<String> titles;

  const PlayGroupEntity({
    required this.name,
    required this.urls,
    required this.titles,
  });
}
