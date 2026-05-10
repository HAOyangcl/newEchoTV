import 'dart:convert';
import '../../domain/entities/favorite_entity.dart';
import '../../domain/repositories/favorite_repository.dart';
import '../datasources/local/prefs_local_datasource.dart';

/// 收藏仓库实现
class FavoriteRepositoryImpl implements FavoriteRepository {
  final PrefsLocalDataSource _localDataSource;

  FavoriteRepositoryImpl({
    required PrefsLocalDataSource localDataSource,
  }) : _localDataSource = localDataSource;

  @override
  Future<List<FavoriteEntity>> getFavorites() async {
    final favoritesJson = await _localDataSource.getFavorites();
    if (favoritesJson == null || favoritesJson.isEmpty) return [];

    try {
      final List<dynamic> list = jsonDecode(favoritesJson);
      return list.map((item) => _favoriteFromJson(item as Map<String, dynamic>)).toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> saveFavorites(List<FavoriteEntity> favorites) async {
    final jsonList = favorites.map((favorite) => _favoriteToJson(favorite)).toList();
    final favoritesJson = jsonEncode(jsonList);
    await _localDataSource.saveFavorites(favoritesJson);
  }

  @override
  Future<void> addFavorite(FavoriteEntity favorite) async {
    final favorites = await getFavorites();

    // 检查是否已存在
    final exists = favorites.any((f) => f.id == favorite.id);
    if (!exists) {
      favorites.insert(0, favorite);
      await saveFavorites(favorites);
    }
  }

  @override
  Future<void> deleteFavorite(String id) async {
    final favorites = await getFavorites();
    favorites.removeWhere((favorite) => favorite.id == id);
    await saveFavorites(favorites);
  }

  @override
  Future<bool> isFavorited(String id) async {
    final favorites = await getFavorites();
    return favorites.any((f) => f.id == id);
  }
}

// JSON 序列化辅助函数
FavoriteEntity _favoriteFromJson(Map<String, dynamic> json) {
  return FavoriteEntity(
    id: json['id'] as String,
    title: json['title'] as String,
    cover: json['cover'] as String,
    year: json['year'] as String?,
    desc: json['desc'] as String?,
    addTime: json['addTime'] as int,
  );
}

Map<String, dynamic> _favoriteToJson(FavoriteEntity favorite) {
  return {
    'id': favorite.id,
    'title': favorite.title,
    'cover': favorite.cover,
    'year': favorite.year,
    'desc': favorite.desc,
    'addTime': favorite.addTime,
  };
}
