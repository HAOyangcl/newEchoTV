import '../../entities/play_record_entity.dart';
import '../../repositories/history_repository.dart';

/// 获取历史记录用例
class GetHistoryUseCase {
  final HistoryRepository _repository;

  GetHistoryUseCase(this._repository);

  Future<List<PlayRecordEntity>> execute() async {
    return _repository.getHistory();
  }
}
