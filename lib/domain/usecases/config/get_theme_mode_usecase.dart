import 'package:flutter/material.dart';
import '../../repositories/config_repository.dart';

/// 获取主题模式用例
class GetThemeModeUseCase {
  final ConfigRepository _repository;

  GetThemeModeUseCase(this._repository);

  Future<ThemeMode> execute() async {
    return _repository.getThemeMode();
  }
}
