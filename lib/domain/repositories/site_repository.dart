import '../entities/site_entity.dart';

/// 站点配置仓库接口
abstract class SiteRepository {
  /// 获取所有站点
  Future<List<SiteEntity>> getSites();

  /// 保存站点列表
  Future<void> saveSites(List<SiteEntity> sites);

  /// 添加站点
  Future<void> addSite(SiteEntity site);

  /// 删除站点
  Future<void> deleteSite(String key);

  /// 更新站点
  Future<void> updateSite(SiteEntity site);

  /// 切换站点启用状态
  Future<void> toggleSite(String key, bool disabled);
}
