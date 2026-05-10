import '../../repositories/favorite_repository.dart';

/// 检查是否已收藏用例
class IsFavoritedUseCase {
  final FavoriteRepository _repository;

  IsFavoritedUseCase(this._repository);

  Future<bool> execute(String id) async {
    if (id.trim().isEmpty) {
      throw ArgumentError('ID cannot be empty');
    }

    return _repository.isFavorited(id);
  }
}
