import '../../entities/douban_entity.dart';
import '../../repositories/douban_repository.dart';

/// 获取豆瓣详情用例
class GetDoubanDetailUseCase {
  final DoubanRepository _repository;

  GetDoubanDetailUseCase(this._repository);

  Future<DoubanEntity?> execute(String id) async {
    return _repository.getDetail(id);
  }
}
