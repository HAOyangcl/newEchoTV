import '../../entities/site_entity.dart';
import '../../repositories/site_repository.dart';

/// 获取站点列表用例
class GetSitesUseCase {
  final SiteRepository _repository;

  GetSitesUseCase(this._repository);

  Future<List<SiteEntity>> execute() async {
    return _repository.getSites();
  }
}
