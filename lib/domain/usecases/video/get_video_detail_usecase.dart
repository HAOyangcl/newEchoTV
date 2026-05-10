import '../../entities/video_entity.dart';
import '../../repositories/video_repository.dart';

/// 获取视频详情用例
class GetVideoDetailUseCase {
  final VideoRepository _repository;

  GetVideoDetailUseCase(this._repository);

  Future<VideoEntity?> execute({
    required String id,
    required String sourceKey,
  }) async {
    return _repository.getDetail(
      id: id,
      sourceKey: sourceKey,
    );
  }
}
