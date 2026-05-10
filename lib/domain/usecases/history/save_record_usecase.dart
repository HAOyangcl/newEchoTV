import '../../entities/play_record_entity.dart';
import '../../repositories/history_repository.dart';

/// 保存播放记录用例
class SaveRecordUseCase {
  final HistoryRepository _repository;

  SaveRecordUseCase(this._repository);

  Future<void> execute(PlayRecordEntity record) async {
    if (record.title.trim().isEmpty) {
      throw ArgumentError('Record title cannot be empty');
    }

    return _repository.saveRecord(record);
  }
}
