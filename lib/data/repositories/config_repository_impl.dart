import 'package:flutter/material.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/config_repository.dart';
import '../datasources/local/prefs_local_datasource.dart';

/// 配置仓库实现
class ConfigRepositoryImpl implements ConfigRepository {
  final PrefsLocalDataSource _localDataSource;

  ConfigRepositoryImpl(this._localDataSource);

  @override
  Future<ThemeMode> getThemeMode() => _localDataSource.getThemeMode();

  @override
  Future<void> setThemeMode(ThemeMode mode) => _localDataSource.setThemeMode(mode);

  @override
  Future<bool> getTeenageMode() => _localDataSource.getTeenageMode();

  @override
  Future<void> setTeenageMode(bool enabled) => _localDataSource.setTeenageMode(enabled);

  @override
  Future<bool> getAggregateSearch() => _localDataSource.getAggregateSearch();

  @override
  Future<void> setAggregateSearch(bool enabled) => _localDataSource.setAggregateSearch(enabled);

  @override
  Future<List<String>> getFilteredKeywords() => _localDataSource.getFilteredKeywords();

  @override
  Future<void> saveFilteredKeywords(List<String> keywords) =>
      _localDataSource.saveFilteredKeywords(keywords);

  @override
  Future<double> getPlayerVolume() => _localDataSource.getPlayerVolume();

  @override
  Future<void> setPlayerVolume(double volume) => _localDataSource.setPlayerVolume(volume);

  @override
  Future<bool> getAdBlockEnabled() => _localDataSource.getAdBlockEnabled();

  @override
  Future<void> setAdBlockEnabled(bool enabled) => _localDataSource.setAdBlockEnabled(enabled);

  @override
  Future<List<String>> getAdBlockKeywords() => _localDataSource.getAdBlockKeywords();

  @override
  Future<void> setAdBlockKeywords(List<String> keywords) =>
      _localDataSource.setAdBlockKeywords(keywords);

  @override
  Future<List<String>> getAdBlockWhitelist() => _localDataSource.getAdBlockWhitelist();

  @override
  Future<void> setAdBlockWhitelist(List<String> whitelist) =>
      _localDataSource.setAdBlockWhitelist(whitelist);

  @override
  Future<Map<String, SkipConfigEntity>> getSkipConfigs() async {
    // 简化实现，实际需要从本地存储读取
    return {};
  }

  @override
  Future<void> saveSkipConfig(String videoId, SkipConfigEntity config) async {
    // 简化实现
  }

  @override
  Future<String> getDoubanProxyType() async {
    // 简化实现，返回默认值
    return 'tencent-cmlius';
  }

  @override
  Future<void> setDoubanProxyType(String type) async {
    // 简化实现
  }

  @override
  Future<bool> getHasAgreedTerms() => _localDataSource.getHasAgreedTerms();

  @override
  Future<void> setHasAgreedTerms(bool agreed) => _localDataSource.setHasAgreedTerms(agreed);
}
