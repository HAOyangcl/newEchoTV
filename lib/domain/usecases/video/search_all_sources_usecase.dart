import '../../entities/video_entity.dart';
import '../../repositories/video_repository.dart';

/// 全源搜索用例
class SearchAllSourcesUseCase {
  final VideoRepository _repository;

  SearchAllSourcesUseCase(this._repository);

  Future<List<VideoEntity>> execute({
    required String query,
    List<String>? sourceKeys,
  }) async {
    if (query.trim().isEmpty) {
      throw ArgumentError('Search query cannot be empty');
    }

    return _repository.searchAll(
      query: query,
      sourceKeys: sourceKeys,
    );
  }
}
