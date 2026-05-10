import '../../entities/favorite_entity.dart';
import '../../repositories/favorite_repository.dart';

/// 添加收藏用例
class AddFavoriteUseCase {
  final FavoriteRepository _repository;

  AddFavoriteUseCase(this._repository);

  Future<void> execute(FavoriteEntity favorite) async {
    if (favorite.id.trim().isEmpty) {
      throw ArgumentError('Favorite ID cannot be empty');
    }
    if (favorite.title.trim().isEmpty) {
      throw ArgumentError('Favorite title cannot be empty');
    }

    return _repository.addFavorite(favorite);
  }
}
