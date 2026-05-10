import 'dart:convert';
import '../../domain/entities/play_record_entity.dart';
import '../../domain/repositories/history_repository.dart';
import '../datasources/local/prefs_local_datasource.dart';

/// 播放历史仓库实现
class HistoryRepositoryImpl implements HistoryRepository {
  final PrefsLocalDataSource _localDataSource;

  HistoryRepositoryImpl({
    required PrefsLocalDataSource localDataSource,
  }) : _localDataSource = localDataSource;

  @override
  Future<List<PlayRecordEntity>> getHistory() async {
    final historyJson = await _localDataSource.getHistory();
    if (historyJson == null || historyJson.isEmpty) return [];

    try {
      final List<dynamic> list = jsonDecode(historyJson);
      return list.map((item) => _playRecordFromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> saveHistory(List<PlayRecordEntity> history) async {
    final jsonList = history.map((record) => _playRecordToJson(record)).toList();
    final historyJson = jsonEncode(jsonList);
    await _localDataSource.saveHistory(historyJson);
  }

  @override
  Future<void> saveRecord(PlayRecordEntity record) async {
    final history = await getHistory();

    // 检查是否已存在相同标题的记录
    final existingIndex = history.indexWhere((r) => r.title == record.title);

    if (existingIndex != -1) {
      // 更新现有记录
      history[existingIndex] = record;
    } else {
      // 添加新记录到列表开头
      history.insert(0, record);

      // 限制历史记录数量（最多100条）
      if (history.length > 100) {
        history.removeRange(100, history.length);
      }
    }

    await saveHistory(history);
  }

  @override
  Future<void> deleteRecord(String title) async {
    final history = await getHistory();
    history.removeWhere((record) => record.title == title);
    await saveHistory(history);
  }

  @override
  Future<void> clearHistory() async {
    await saveHistory([]);
  }
}

// JSON 序列化辅助函数
PlayRecordEntity _playRecordFromJson(Map<String, dynamic> json) {
  return PlayRecordEntity(
    title: json['title'] as String,
    sourceName: json['sourceName'] as String,
    cover: json['cover'] as String,
    year: json['year'] as String?,
    index: json['index'] as int,
    totalEpisodes: json['totalEpisodes'] as int,
    playTime: (json['playTime'] as num).toDouble(),
    totalTime: (json['totalTime'] as num).toDouble(),
    saveTime: json['saveTime'] as int,
    searchTitle: json['searchTitle'] as String,
    doubanId: json['doubanId'] as String?,
  );
}

Map<String, dynamic> _playRecordToJson(PlayRecordEntity record) {
  return {
    'title': record.title,
    'sourceName': record.sourceName,
    'cover': record.cover,
    'year': record.year,
    'index': record.index,
    'totalEpisodes': record.totalEpisodes,
    'playTime': record.playTime,
    'totalTime': record.totalTime,
    'saveTime': record.saveTime,
    'searchTitle': record.searchTitle,
    'doubanId': record.doubanId,
  };
}
