/// 直播频道实体
class LiveChannelEntity {
  final String name;
  final List<String> urls;
  final String? logo;
  final String? group;

  const LiveChannelEntity({
    required this.name,
    required this.urls,
    this.logo,
    this.group,
  });
}

/// 直播源实体
class LiveSourceEntity {
  final String id;
  final String name;
  final String url;
  final String type; // 'remote' | 'local'
  final bool enabled;

  const LiveSourceEntity({
    required this.id,
    required this.name,
    required this.url,
    required this.type,
    required this.enabled,
  });
}
