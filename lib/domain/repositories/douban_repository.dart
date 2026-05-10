import '../entities/douban_entity.dart';

/// 豆瓣数据仓库接口
abstract class DoubanRepository {
  /// 获取详情
  Future<DoubanEntity?> getDetail(String id);

  /// 获取列表（热门/最新/推荐）
  Future<List<DoubanEntity>> getList({
    required String type,
    String tag = '热门',
    int count = 20,
  });

  /// 获取 Rexxar 列表
  Future<List<DoubanEntity>> getRexxarList({
    required String kind,
    required String category,
    required String type,
    int count = 20,
  });

  /// 获取推荐列表
  Future<List<DoubanEntity>> getRecommendList({
    required String kind,
    Map<String, String>? filters,
  });

  /// 搜索
  Future<List<DoubanEntity>> search(String query);
}
