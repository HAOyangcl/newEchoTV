import '../entities/play_record_entity.dart';

/// 播放历史仓库接口
abstract class HistoryRepository {
  /// 获取历史记录
  Future<List<PlayRecordEntity>> getHistory();

  /// 保存历史记录
  Future<void> saveHistory(List<PlayRecordEntity> history);

  /// 添加或更新记录
  Future<void> saveRecord(PlayRecordEntity record);

  /// 删除记录
  Future<void> deleteRecord(String title);

  /// 清空历史
  Future<void> clearHistory();
}
