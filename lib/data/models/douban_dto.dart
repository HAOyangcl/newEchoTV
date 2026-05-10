/// 豆瓣 DTO（数据传输对象 - 映射豆瓣 API 响应）
class DoubanDto {
  final String id;
  final String title;
  final String rate;
  final String cover;
  final String url;
  final String? year;
  final String? desc;

  DoubanDto({
    required this.id,
    required this.title,
    required this.rate,
    required this.cover,
    required this.url,
    this.year,
    this.desc,
  });

  factory DoubanDto.fromJson(Map<String, dynamic> json) {
    // 豆瓣 API 返回的图片 URL 在 pic 对象中，不是 cover 字段
    String coverUrl = '';
    if (json['pic'] != null) {
      final pic = json['pic'] as Map<String, dynamic>?;
      coverUrl = pic?['normal']?.toString() ?? pic?['large']?.toString() ?? '';
    } else if (json['cover'] != null) {
      coverUrl = json['cover'].toString();
    }
    
    return DoubanDto(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      rate: json['rate']?.toString() ?? '0.0',
      cover: coverUrl,
      url: json['url']?.toString() ?? '',
      year: json['year']?.toString(),
      desc: json['desc']?.toString(),
    );
  }
}
