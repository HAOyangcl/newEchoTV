import '../../repositories/history_repository.dart';

/// 清空历史记录用例
class ClearHistoryUseCase {
  final HistoryRepository _repository;

  ClearHistoryUseCase(this._repository);

  Future<void> execute() async {
    return _repository.clearHistory();
  }
}
