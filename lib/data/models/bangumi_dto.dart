/// Bangumi DTO（数据传输对象 - 映射 Bangumi API 响应）
class BangumiDto {
  final String id;
  final String name;
  final String nameCn; // 中文名称
  final double score;
  final String image;
  final String url;
  final int? year;
  final String? summary;
  final List<String> tags;

  BangumiDto({
    required this.id,
    required this.name,
    required this.nameCn,
    required this.score,
    required this.image,
    required this.url,
    this.year,
    this.summary,
    this.tags = const [],
  });

  factory BangumiDto.fromJson(Map<String, dynamic> json) {
    // 提取年份从 air_date (格式: "2024-01-01")
    int? year;
    if (json['air_date'] != null) {
      try {
        year = int.parse(json['air_date'].toString().substring(0, 4));
      } catch (_) {}
    }

    // 提取标签
    final List<String> tags = [];
    if (json['tags'] != null && json['tags'] is List) {
      for (var tag in json['tags']) {
        if (tag is Map && tag['name'] != null) {
          tags.add(tag['name'].toString());
        }
      }
    }

    return BangumiDto(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      nameCn: json['name_cn']?.toString() ?? json['name']?.toString() ?? '',
      score: (json['rating']?['score'] as num?)?.toDouble() ?? 0.0,
      image: json['images']?['large']?.toString() ?? 
             json['images']?['common']?.toString() ?? 
             json['images']?['medium']?.toString() ?? '',
      url: json['url']?.toString() ?? '',
      year: year,
      summary: json['summary']?.toString(),
      tags: tags,
    );
  }
}
