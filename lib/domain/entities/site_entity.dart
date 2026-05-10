/// 站点配置实体
class SiteEntity {
  final String key;
  final String name;
  final String api;
  final String? detail;
  final String from; // 'custom' | 'subscription'
  final bool disabled;
  final String? subscriptionId;

  const SiteEntity({
    required this.key,
    required this.name,
    required this.api,
    this.detail,
    required this.from,
    required this.disabled,
    this.subscriptionId,
  });

  SiteEntity copyWith({
    String? key,
    String? name,
    String? api,
    String? detail,
    String? from,
    bool? disabled,
    String? subscriptionId,
  }) {
    return SiteEntity(
      key: key ?? this.key,
      name: name ?? this.name,
      api: api ?? this.api,
      detail: detail ?? this.detail,
      from: from ?? this.from,
      disabled: disabled ?? this.disabled,
      subscriptionId: subscriptionId ?? this.subscriptionId,
    );
  }
}
