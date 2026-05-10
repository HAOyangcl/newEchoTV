/// 站点配置 DTO
class SiteDto {
  final String key;
  final String name;
  final String api;
  final String? detail;
  final String from;
  final bool disabled;
  final String? subscriptionId;

  SiteDto({
    required this.key,
    required this.name,
    required this.api,
    this.detail,
    required this.from,
    required this.disabled,
    this.subscriptionId,
  });

  factory SiteDto.fromJson(Map<String, dynamic> json) {
    return SiteDto(
      key: json['key'] ?? '',
      name: json['name'] ?? '',
      api: json['api'] ?? '',
      detail: json['detail'],
      from: json['from'] ?? 'custom',
      disabled: json['disabled'] ?? false,
      subscriptionId: json['subscriptionId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'name': name,
      'api': api,
      'detail': detail,
      'from': from,
      'disabled': disabled,
      'subscriptionId': subscriptionId,
    };
  }
}
