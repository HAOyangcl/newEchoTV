import 'package:flutter/material.dart';
import '../../repositories/config_repository.dart';

/// 设置主题模式用例
class SetThemeModeUseCase {
  final ConfigRepository _repository;

  SetThemeModeUseCase(this._repository);

  Future<void> execute(ThemeMode mode) async {
    await _repository.setThemeMode(mode);
  }
}
