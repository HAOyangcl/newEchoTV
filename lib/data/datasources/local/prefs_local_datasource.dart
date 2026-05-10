import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/storage_keys.dart';
import '../../models/site_dto.dart';

/// SharedPreferences 本地数据源
class PrefsLocalDataSource {
  final SharedPreferences _prefs;

  PrefsLocalDataSource(this._prefs);

  /// 创建实例
  static Future<PrefsLocalDataSource> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PrefsLocalDataSource(prefs);
  }

  // ===== 主题配置 =====

  Future<ThemeMode> getThemeMode() async {
    final mode = _prefs.getString(StorageKeys.themeMode);
    switch (mode) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    String value;
    switch (mode) {
      case ThemeMode.light:
        value = 'light';
        break;
      case ThemeMode.dark:
        value = 'dark';
        break;
      default:
        value = 'system';
    }
    await _prefs.setString(StorageKeys.themeMode, value);
  }

  // ===== 青少年模式 =====

  Future<bool> getTeenageMode() async {
    return _prefs.getBool(StorageKeys.teenageMode) ?? false;
  }

  Future<void> setTeenageMode(bool enabled) async {
    await _prefs.setBool(StorageKeys.teenageMode, enabled);
  }

  // ===== 聚合搜索 =====

  Future<bool> getAggregateSearch() async {
    return _prefs.getBool(StorageKeys.aggregateSearch) ?? true;
  }

  Future<void> setAggregateSearch(bool enabled) async {
    await _prefs.setBool(StorageKeys.aggregateSearch, enabled);
  }

  // ===== 过滤关键词 =====

  Future<List<String>> getFilteredKeywords() async {
    final keywords = _prefs.getStringList(StorageKeys.filteredKeywords);
    return keywords ?? [];
  }

  Future<void> saveFilteredKeywords(List<String> keywords) async {
    await _prefs.setStringList(StorageKeys.filteredKeywords, keywords);
  }

  // ===== 播放器音量 =====

  Future<double> getPlayerVolume() async {
    return _prefs.getDouble(StorageKeys.playerVolume) ?? 0.5;
  }

  Future<void> setPlayerVolume(double volume) async {
    await _prefs.setDouble(StorageKeys.playerVolume, volume);
  }

  // ===== 广告拦截配置 =====

  Future<bool> getAdBlockEnabled() async {
    return _prefs.getBool(StorageKeys.adBlockEnabled) ?? true;
  }

  Future<void> setAdBlockEnabled(bool enabled) async {
    await _prefs.setBool(StorageKeys.adBlockEnabled, enabled);
  }

  Future<List<String>> getAdBlockKeywords() async {
    final keywords = _prefs.getStringList(StorageKeys.adBlockKeywords);
    return keywords ?? [];
  }

  Future<void> setAdBlockKeywords(List<String> keywords) async {
    await _prefs.setStringList(StorageKeys.adBlockKeywords, keywords);
  }

  Future<List<String>> getAdBlockWhitelist() async {
    final whitelist = _prefs.getStringList(StorageKeys.adBlockWhitelist);
    return whitelist ?? [];
  }

  Future<void> setAdBlockWhitelist(List<String> whitelist) async {
    await _prefs.setStringList(StorageKeys.adBlockWhitelist, whitelist);
  }

  // ===== 站点配置 =====

  Future<List<SiteDto>> getSites() async {
    final sitesJson = _prefs.getString(StorageKeys.sites);
    if (sitesJson == null || sitesJson.isEmpty) return [];

    try {
      final List<dynamic> list = jsonDecode(sitesJson);
      return list.map((item) => SiteDto.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveSites(List<SiteDto> sites) async {
    final jsonList = sites.map((s) => s.toJson()).toList();
    await _prefs.setString(StorageKeys.sites, jsonEncode(jsonList));
  }

  // ===== 协议同意状态 =====

  Future<bool> getHasAgreedTerms() async {
    return _prefs.getBool(StorageKeys.hasAgreedTerms) ?? false;
  }

  Future<void> setHasAgreedTerms(bool agreed) async {
    await _prefs.setBool(StorageKeys.hasAgreedTerms, agreed);
  }

  // ===== 播放历史 =====

  Future<String?> getHistory() async {
    return _prefs.getString(StorageKeys.history);
  }

  Future<void> saveHistory(String historyJson) async {
    await _prefs.setString(StorageKeys.history, historyJson);
  }

  // ===== 收藏 =====

  Future<String?> getFavorites() async {
    return _prefs.getString(StorageKeys.favorites);
  }

  Future<void> saveFavorites(String favoritesJson) async {
    await _prefs.setString(StorageKeys.favorites, favoritesJson);
  }
}
