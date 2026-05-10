import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../domain/entities/douban_entity.dart';

/// 豆瓣数据缓存数据源（基于 SharedPreferences）
class DoubanCacheDataSource {
  static const String _prefix = 'douban_cache_';
  static const String _listPrefix = 'douban_list_cache_';
  static const String _timestampSuffix = '_timestamp';

  /// 缓存有效期（毫秒），默认 24 小时
  static const int cacheValidityMs = 24 * 60 * 60 * 1000;

  final SharedPreferences _prefs;

  DoubanCacheDataSource(this._prefs);

  /// 工厂方法：创建缓存数据源实例
  static Future<DoubanCacheDataSource> create() async {
    final prefs = await SharedPreferences.getInstance();
    return DoubanCacheDataSource(prefs);
  }

  // ===== 详情缓存 =====

  /// 获取详情缓存
  DoubanEntity? getDetailCache(String id) {
    final timestampKey = '$_prefix$id$_timestampSuffix';
    final cachedAt = _prefs.getInt(timestampKey);

    if (cachedAt == null) return null;

    // 检查是否过期
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - cachedAt > cacheValidityMs) {
      // 清除过期缓存
      clearDetailCache(id);
      return null;
    }

    final dataKey = '$_prefix$id';
    final jsonString = _prefs.getString(dataKey);
    if (jsonString == null) return null;

    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return DoubanEntity(
        id: json['id'] as String,
        title: json['title'] as String,
        rate: json['rate'] as String,
        cover: json['cover'] as String,
        url: json['url'] as String,
        year: json['year'] as String?,
        desc: json['desc'] as String?,
      );
    } catch (e) {
      return null;
    }
  }

  /// 保存详情缓存
  Future<void> saveDetailCache(String id, DoubanEntity entity) async {
    final dataKey = '$_prefix$id';
    final timestampKey = '$_prefix$id$_timestampSuffix';

    final json = {
      'id': entity.id,
      'title': entity.title,
      'rate': entity.rate,
      'cover': entity.cover,
      'url': entity.url,
      'year': entity.year,
      'desc': entity.desc,
    };

    await _prefs.setString(dataKey, jsonEncode(json));
    await _prefs.setInt(timestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  /// 清除详情缓存
  Future<void> clearDetailCache(String id) async {
    final dataKey = '$_prefix$id';
    final timestampKey = '$_prefix$id$_timestampSuffix';
    await _prefs.remove(dataKey);
    await _prefs.remove(timestampKey);
  }

  // ===== 列表缓存 =====

  /// 获取列表缓存
  List<DoubanEntity>? getListCache({required String type, String tag = '热门'}) {
    final cacheKey = '$_listPrefix${type}_$tag';
    final timestampKey = '$cacheKey$_timestampSuffix';

    final cachedAt = _prefs.getInt(timestampKey);
    if (cachedAt == null) return null;

    // 检查是否过期
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - cachedAt > cacheValidityMs) {
      clearListCache(type: type, tag: tag);
      return null;
    }

    final jsonString = _prefs.getString(cacheKey);
    if (jsonString == null) return null;

    try {
      final List<dynamic> list = jsonDecode(jsonString);
      return list.map((item) {
        final json = item as Map<String, dynamic>;
        return DoubanEntity(
          id: json['id'] as String,
          title: json['title'] as String,
          rate: json['rate'] as String,
          cover: json['cover'] as String,
          url: json['url'] as String,
          year: json['year'] as String?,
          desc: json['desc'] as String?,
        );
      }).toList();
    } catch (e) {
      return null;
    }
  }

  /// 保存列表缓存
  Future<void> saveListCache({
    required String type,
    String tag = '热门',
    required List<DoubanEntity> entities,
  }) async {
    final cacheKey = '$_listPrefix${type}_$tag';
    final timestampKey = '$cacheKey$_timestampSuffix';

    final jsonList = entities.map((e) => {
      'id': e.id,
      'title': e.title,
      'rate': e.rate,
      'cover': e.cover,
      'url': e.url,
      'year': e.year,
      'desc': e.desc,
    }).toList();

    await _prefs.setString(cacheKey, jsonEncode(jsonList));
    await _prefs.setInt(timestampKey, DateTime.now().millisecondsSinceEpoch);
  }

  /// 清除列表缓存
  Future<void> clearListCache({required String type, String tag = '热门'}) async {
    final cacheKey = '$_listPrefix${type}_$tag';
    final timestampKey = '$cacheKey$_timestampSuffix';
    await _prefs.remove(cacheKey);
    await _prefs.remove(timestampKey);
  }

  /// 清除所有豆瓣缓存
  Future<void> clearAllCache() async {
    final keys = _prefs.getKeys();
    for (final key in keys) {
      if (key.startsWith(_prefix) || key.startsWith(_listPrefix)) {
        await _prefs.remove(key);
      }
    }
  }
}
