import 'package:flutter/material.dart';
import '../entities/category_entity.dart';

/// 配置存储仓库接口
abstract class ConfigRepository {
  // 主题配置
  Future<ThemeMode> getThemeMode();
  Future<void> setThemeMode(ThemeMode mode);

  // 青少年模式
  Future<bool> getTeenageMode();
  Future<void> setTeenageMode(bool enabled);

  // 聚合搜索
  Future<bool> getAggregateSearch();
  Future<void> setAggregateSearch(bool enabled);

  // 过滤关键词
  Future<List<String>> getFilteredKeywords();
  Future<void> saveFilteredKeywords(List<String> keywords);

  // 播放器音量
  Future<double> getPlayerVolume();
  Future<void> setPlayerVolume(double volume);

  // 广告拦截配置
  Future<bool> getAdBlockEnabled();
  Future<void> setAdBlockEnabled(bool enabled);
  Future<List<String>> getAdBlockKeywords();
  Future<void> setAdBlockKeywords(List<String> keywords);
  Future<List<String>> getAdBlockWhitelist();
  Future<void> setAdBlockWhitelist(List<String> whitelist);

  // 跳过片头片尾配置
  Future<Map<String, SkipConfigEntity>> getSkipConfigs();
  Future<void> saveSkipConfig(String videoId, SkipConfigEntity config);

  // 豆瓣代理类型
  Future<String> getDoubanProxyType();
  Future<void> setDoubanProxyType(String type);

  // 协议同意状态
  Future<bool> getHasAgreedTerms();
  Future<void> setHasAgreedTerms(bool agreed);
}
