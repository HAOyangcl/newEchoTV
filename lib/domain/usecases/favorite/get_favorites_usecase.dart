import '../../entities/favorite_entity.dart';
import '../../repositories/favorite_repository.dart';

/// 获取收藏列表用例
class GetFavoritesUseCase {
  final FavoriteRepository _repository;

  GetFavoritesUseCase(this._repository);

  Future<List<FavoriteEntity>> execute() async {
    return _repository.getFavorites();
  }
}
