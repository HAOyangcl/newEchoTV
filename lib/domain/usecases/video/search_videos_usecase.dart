import '../../entities/video_entity.dart';
import '../../repositories/video_repository.dart';

/// 搜索视频用例
class SearchVideosUseCase {
  final VideoRepository _repository;

  SearchVideosUseCase(this._repository);

  Future<List<VideoEntity>> execute({
    required String query,
    required String sourceKey,
    int page = 1,
  }) async {
    if (query.trim().isEmpty) {
      throw ArgumentError('Search query cannot be empty');
    }

    return _repository.search(
      query: query,
      sourceKey: sourceKey,
      page: page,
    );
  }
}
