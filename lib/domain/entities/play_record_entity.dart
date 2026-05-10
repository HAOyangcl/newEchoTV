/// 播放记录实体
class PlayRecordEntity {
  final String title;
  final String sourceName;
  final String cover;
  final String? year;
  final int index;
  final int totalEpisodes;
  final double playTime;
  final double totalTime;
  final int saveTime;
  final String searchTitle;
  final String? doubanId;

  const PlayRecordEntity({
    required this.title,
    required this.sourceName,
    required this.cover,
    this.year,
    required this.index,
    required this.totalEpisodes,
    required this.playTime,
    required this.totalTime,
    required this.saveTime,
    required this.searchTitle,
    this.doubanId,
  });
}
