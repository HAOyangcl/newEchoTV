import '../../entities/douban_entity.dart';
import '../../repositories/douban_repository.dart';

/// 获取豆瓣列表用例
class GetDoubanListUseCase {
  final DoubanRepository _repository;

  GetDoubanListUseCase(this._repository);

  Future<List<DoubanEntity>> execute({
    required String type,
    String tag = '热门',
    int count = 20,
  }) async {
    return _repository.getList(
      type: type,
      tag: tag,
      count: count,
    );
  }
}
