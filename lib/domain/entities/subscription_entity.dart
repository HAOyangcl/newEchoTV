/// 订阅实体
class SubscriptionEntity {
  final String id;
  final String name;
  final String url;
  final bool autoUpdate;
  final DateTime? lastUpdate;
  final bool enabled;

  const SubscriptionEntity({
    required this.id,
    required this.name,
    required this.url,
    required this.autoUpdate,
    this.lastUpdate,
    required this.enabled,
  });

  SubscriptionEntity copyWith({
    String? id,
    String? name,
    String? url,
    bool? autoUpdate,
    DateTime? lastUpdate,
    bool? enabled,
  }) {
    return SubscriptionEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      url: url ?? this.url,
      autoUpdate: autoUpdate ?? this.autoUpdate,
      lastUpdate: lastUpdate ?? this.lastUpdate,
      enabled: enabled ?? this.enabled,
    );
  }
}
