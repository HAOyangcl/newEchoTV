import '../../entities/live_entity.dart';
import '../../repositories/live_repository.dart';

/// 解析 M3U 用例
class ParseM3UUseCase {
  final LiveRepository _repository;

  ParseM3UUseCase(this._repository);

  Future<List<LiveChannelEntity>> execute(String content) async {
    if (content.trim().isEmpty) {
      throw ArgumentError('M3U content cannot be empty');
    }

    return _repository.parseM3U(content);
  }
}
