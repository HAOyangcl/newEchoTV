import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/cached_douban_service.dart';
import '../../services/bangumi_service.dart';
import '../../models/movie.dart';

/// 探索页面列表 Provider（带状态保持和缓存）
/// 使用 autoDispose: false 来保持状态，避免 Tab 切换时重新加载
/// key 用于区分不同的筛选条件
class ExploreListKey {
  final String type;
  final String primarySelection;
  final String secondarySelection;
  final Map<String, String> multiLevelFilters;

  const ExploreListKey({
    required this.type,
    required this.primarySelection,
    required this.secondarySelection,
    this.multiLevelFilters = const {},
  });

  @override
  int get hashCode => Object.hash(
    type,
    primarySelection,
    secondarySelection,
    Object.hashAllUnordered(multiLevelFilters.entries.map((e) => '${e.key}=${e.value}')),
  );

  @override
  bool operator ==(Object other) {
    if (other is! ExploreListKey) return false;
    return type == other.type &&
        primarySelection == other.primarySelection &&
        secondarySelection == other.secondarySelection &&
        _mapEquals(multiLevelFilters, other.multiLevelFilters);
  }

  static bool _mapEquals(Map<String, String> a, Map<String, String> b) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key) || a[key] != b[key]) return false;
    }
    return true;
  }
}

/// 探索页面列表 Provider
/// 这个 Provider 会保持状态不被销毁，实现快速切换
/// 使用带缓存的服务，优先返回缓存数据
final exploreListProvider = FutureProvider.family<List<DoubanSubject>, ExploreListKey>(
  (ref, key) async {
    ref.keepAlive(); // 关键：保持状态不被自动销毁
    final service = ref.watch(cachedDoubanServiceProvider);

    // 根据类型和筛选条件获取数据（会自动使用缓存）
    if (key.type == 'movie') {
      if (key.primarySelection == '全部') {
        return service.getRecommendList('movie', key.multiLevelFilters);
      } else {
        return service.getRexxarList(
          kind: 'movie',
          category: key.primarySelection,
          type: key.secondarySelection,
        );
      }
    } else if (key.type == 'tv') {
      if (key.primarySelection == '全部') {
        // 电视剧：添加 format 为'电视剧'，并合并用户筛选参数
        final filters = <String, String>{'format': '电视剧', ...key.multiLevelFilters};
        debugPrint(' 使用 getRecommendList 获取电视剧数据，筛选: $filters');
        return service.getRecommendList('tv', filters);
      } else {
        return service.getRexxarList(
          kind: 'tv',
          category: key.secondarySelection,
          type: key.secondarySelection,
        );
      }
    } else if (key.type == 'show') {
      if (key.primarySelection == '全部') {
        // 综艺：添加 format 为'综艺'，并合并用户筛选参数
        final filters = <String, String>{'format': '综艺', ...key.multiLevelFilters};
        debugPrint(' 使用 getRecommendList 获取综艺数据，筛选: $filters');
        return service.getRecommendList('tv', filters);
      } else {
        return service.getRexxarList(
          kind: 'tv',
          category: key.secondarySelection,
          type: key.secondarySelection,
        );
      }
    } else if (key.type == 'anime') {
      // 使用 Bangumi API 获取动漫数据
      final bangumiService = ref.read(bangumiServiceProvider);
      
      // 当选择"全部"时，根据多级筛选参数决定类型
      if (key.primarySelection == '全部') {
        debugPrint('🎌 使用 Bangumi 获取全部动漫数据，筛选: ${key.multiLevelFilters}');
        
        // 传递多级筛选参数给 Bangumi 服务
        return bangumiService.getHotAnime(
          type: 'tv', 
          count: 24,
          filters: key.multiLevelFilters.isNotEmpty ? key.multiLevelFilters : null,
        );
      } else if (key.primarySelection == '番剧') {
        debugPrint('🎌 使用 Bangumi 获取番剧数据');
        return bangumiService.getHotAnime(type: 'tv', count: 24);
      } else {
        debugPrint('🎌 使用 Bangumi 获取剧场版数据');
        return bangumiService.getHotAnime(type: 'movie', count: 24);
      }
    }

    return service.getRexxarList(
      kind: 'movie',
      category: '热门',
      type: '全部',
    );
  },
);

/// 首页热门电影 Provider（带缓存和状态保持）
final hotMoviesProvider = FutureProvider<List<DoubanSubject>>((ref) async {
  ref.keepAlive();
  final service = ref.watch(cachedDoubanServiceProvider);
  return service.getRexxarList(
    kind: 'movie',
    category: '热门',
    type: '全部',
    count: 12,
  );
});

/// 首页热门剧集 Provider（带缓存和状态保持）
final hotTvShowsProvider = FutureProvider<List<DoubanSubject>>((ref) async {
  ref.keepAlive();
  final service = ref.watch(cachedDoubanServiceProvider);
  return service.getRexxarList(
    kind: 'tv',
    category: 'tv',
    type: 'tv',
    count: 12,
  );
});

/// 首页热门综艺 Provider（带缓存和状态保持）
final hotVarietyShowsProvider = FutureProvider<List<DoubanSubject>>((ref) async {
  ref.keepAlive();
  final service = ref.watch(cachedDoubanServiceProvider);
  return service.getRexxarList(
    kind: 'tv',
    category: 'show',
    type: 'show',
    count: 12,
  );
});
