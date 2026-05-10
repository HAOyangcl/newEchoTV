/// 豆瓣影视实体
class DoubanEntity {
  final String id;
  final String title;
  final String rate;
  final String cover;
  final String url;
  final String? year;
  final String? desc;

  const DoubanEntity({
    required this.id,
    required this.title,
    required this.rate,
    required this.cover,
    required this.url,
    this.year,
    this.desc,
  });
}
