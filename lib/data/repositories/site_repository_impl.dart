import '../../domain/entities/site_entity.dart';
import '../../domain/repositories/site_repository.dart';
import '../datasources/local/prefs_local_datasource.dart';
import '../models/mappers/site_mapper.dart';

/// 站点配置仓库实现
class SiteRepositoryImpl implements SiteRepository {
  final PrefsLocalDataSource _localDataSource;

  SiteRepositoryImpl(this._localDataSource);

  @override
  Future<List<SiteEntity>> getSites() async {
    final dtos = await _localDataSource.getSites();
    return dtos.map(SiteMapper.toEntity).toList();
  }

  @override
  Future<void> saveSites(List<SiteEntity> sites) async {
    final dtos = sites.map(SiteMapper.toDto).toList();
    await _localDataSource.saveSites(dtos);
  }

  @override
  Future<void> addSite(SiteEntity site) async {
    final sites = await getSites();
    sites.add(site);
    await saveSites(sites);
  }

  @override
  Future<void> deleteSite(String key) async {
    final sites = await getSites();
    sites.removeWhere((s) => s.key == key);
    await saveSites(sites);
  }

  @override
  Future<void> updateSite(SiteEntity site) async {
    final sites = await getSites();
    final index = sites.indexWhere((s) => s.key == site.key);
    if (index != -1) {
      sites[index] = site;
      await saveSites(sites);
    }
  }

  @override
  Future<void> toggleSite(String key, bool disabled) async {
    final sites = await getSites();
    final index = sites.indexWhere((s) => s.key == key);
    if (index != -1) {
      sites[index] = sites[index].copyWith(disabled: disabled);
      await saveSites(sites);
    }
  }
}
