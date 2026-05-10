import '../../repositories/history_repository.dart';

/// 删除历史记录用例
class DeleteRecordUseCase {
  final HistoryRepository _repository;

  DeleteRecordUseCase(this._repository);

  Future<void> execute(String title) async {
    if (title.trim().isEmpty) {
      throw ArgumentError('Title cannot be empty');
    }

    return _repository.deleteRecord(title);
  }
}
