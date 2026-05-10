import '../entities/favorite_entity.dart';

/// 收藏仓库接口
abstract class FavoriteRepository {
  /// 获取收藏列表
  Future<List<FavoriteEntity>> getFavorites();

  /// 保存收藏列表
  Future<void> saveFavorites(List<FavoriteEntity> favorites);

  /// 添加收藏
  Future<void> addFavorite(FavoriteEntity favorite);

  /// 删除收藏
  Future<void> deleteFavorite(String id);

  /// 检查是否已收藏
  Future<bool> isFavorited(String id);
}
