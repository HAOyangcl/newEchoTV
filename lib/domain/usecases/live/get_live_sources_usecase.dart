import '../../entities/live_entity.dart';
import '../../repositories/live_repository.dart';

/// 获取直播源用例
class GetLiveSourcesUseCase {
  final LiveRepository _repository;

  GetLiveSourcesUseCase(this._repository);

  Future<List<LiveSourceEntity>> execute() async {
    return _repository.getSources();
  }
}
