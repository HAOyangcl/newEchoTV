import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/site.dart';
import '../services/config_service.dart';
import '../services/douban_service.dart';

final historyProvider = NotifierProvider<HistoryNotifier, AsyncValue<List<PlayRecord>>>(HistoryNotifier.new);

// Provider for getting the latest record only (for home page)
final latestHistoryProvider = Provider<AsyncValue<PlayRecord?>>((ref) {
  final historyAsync = ref.watch(historyProvider);
  return historyAsync.when(
    data: (history) => history.isNotEmpty ? AsyncData(history.first) : const AsyncData(null),
    loading: () => const AsyncLoading(),
    error: (e, st) => AsyncError(e, st),
  );
});

class HistoryNotifier extends Notifier<AsyncValue<List<PlayRecord>>> {
  @override
  AsyncValue<List<PlayRecord>> build() {
    _loadHistory();
    return const AsyncLoading();
  }

  Future<void> _loadHistory() async {
    final service = ref.read(configServiceProvider);
    try {
      final history = await service.getHistory();
      
      // 修复旧记录中缺失的封面图片
      final updatedHistory = await _fixMissingCovers(history);
      
      if (updatedHistory.length != history.length) {
        // 如果有更新，保存修复后的数据
        await service.saveHistory(updatedHistory);
        debugPrint('✅ 已修复 ${history.length - updatedHistory.length} 条历史记录的封面');
      }
      
      state = AsyncData(updatedHistory);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
  
  /// 修复缺失封面的历史记录
  Future<List<PlayRecord>> _fixMissingCovers(List<PlayRecord> history) async {
    final doubanService = ref.read(doubanServiceProvider);
    final fixedRecords = <PlayRecord>[];
    
    for (final record in history) {
      if (record.cover.isEmpty && record.doubanId != null && record.doubanId!.isNotEmpty) {
        // 尝试从豆瓣获取封面
        try {
          final subject = await doubanService.getDetail(record.doubanId!);
          if (subject != null && subject.cover.isNotEmpty) {
            fixedRecords.add(PlayRecord(
              title: record.title,
              sourceName: record.sourceName,
              cover: subject.cover,
              year: record.year,
              index: record.index,
              totalEpisodes: record.totalEpisodes,
              playTime: record.playTime,
              totalTime: record.totalTime,
              saveTime: record.saveTime,
              searchTitle: record.searchTitle,
              doubanId: record.doubanId,
            ));
            debugPrint('🖼️ 已修复封面: ${record.searchTitle}');
            continue;
          }
        } catch (e) {
          debugPrint('⚠️ 获取封面失败: ${record.searchTitle}, error: $e');
        }
      }
      fixedRecords.add(record);
    }
    
    return fixedRecords;
  }

  Future<void> saveRecord(PlayRecord record) async {
    final service = ref.read(configServiceProvider);
    
    // 获取当前列表并更新
    final currentHistory = state.value ?? [];
    final updatedHistory = List<PlayRecord>.from(currentHistory);
    
    updatedHistory.removeWhere((r) => r.searchTitle == record.searchTitle);
    updatedHistory.insert(0, record);
    if (updatedHistory.length > 20) updatedHistory.removeLast();
    
    // 先更新 UI 状态，实现秒开感
    state = AsyncData(updatedHistory);
    
    // 异步持久化
    await service.saveHistory(updatedHistory);
  }

  Future<void> clearHistory() async {
    final service = ref.read(configServiceProvider);
    state = const AsyncData([]);
    await service.saveHistory([]);
  }

  Future<void> removeRecord(String searchTitle) async {
    final service = ref.read(configServiceProvider);
    final currentHistory = state.value ?? [];
    final updatedHistory = currentHistory.where((r) => r.searchTitle != searchTitle).toList();
    
    state = AsyncData(updatedHistory);
    await service.saveHistory(updatedHistory);
  }
}
