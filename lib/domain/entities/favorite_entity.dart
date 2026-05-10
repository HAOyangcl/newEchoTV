/// 收藏实体
class FavoriteEntity {
  final String id;
  final String title;
  final String cover;
  final String? year;
  final String? desc;
  final int addTime;

  const FavoriteEntity({
    required this.id,
    required this.title,
    required this.cover,
    this.year,
    this.desc,
    required this.addTime,
  });
}
