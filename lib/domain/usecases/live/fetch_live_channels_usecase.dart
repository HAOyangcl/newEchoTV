import '../../entities/live_entity.dart';
import '../../repositories/live_repository.dart';

/// 获取直播频道用例
class FetchLiveChannelsUseCase {
  final LiveRepository _repository;

  FetchLiveChannelsUseCase(this._repository);

  Future<List<LiveChannelEntity>> execute(String url) async {
    if (url.trim().isEmpty) {
      throw ArgumentError('URL cannot be empty');
    }

    return _repository.fetchChannels(url);
  }
}
