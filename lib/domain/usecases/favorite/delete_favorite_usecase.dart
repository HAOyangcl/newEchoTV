import '../../repositories/favorite_repository.dart';

/// 删除收藏用例
class DeleteFavoriteUseCase {
  final FavoriteRepository _repository;

  DeleteFavoriteUseCase(this._repository);

  Future<void> execute(String id) async {
    if (id.trim().isEmpty) {
      throw ArgumentError('Favorite ID cannot be empty');
    }

    return _repository.deleteFavorite(id);
  }
}
