import '../../entities/live_entity.dart';
import '../../repositories/live_repository.dart';

/// 保存直播源用例
class SaveLiveSourcesUseCase {
  final LiveRepository _repository;

  SaveLiveSourcesUseCase(this._repository);

  Future<void> execute(List<LiveSourceEntity> sources) async {
    return _repository.saveSources(sources);
  }
}
