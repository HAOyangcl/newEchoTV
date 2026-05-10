# EchoTV Clean Architecture 迁移进度报告

## 迁移概述

本次迁移采用**渐进式策略**，通过导出文件保持向后兼容，确保现有代码无需立即修改即可正常工作。新架构已建立完整的基础设施，可以逐步迁移现有代码。

---

## 已完成的工作

### 1. Core 层基础设施 ✅

| 文件 | 状态 | 说明 |
|------|------|------|
| `lib/core/theme/app_theme.dart` | ✅ 完成 | Zen 主题系统 |
| `lib/core/constants/app_constants.dart` | ✅ 完成 | 应用常量定义 |
| `lib/core/constants/storage_keys.dart` | ✅ 完成 | SharedPreferences 键名 |
| `lib/core/network/dio_client.dart` | ✅ 完成 | Dio 客户端工厂 |

### 2. Domain 层 ✅

| 类型 | 数量 | 状态 |
|------|------|------|
| Entities | 8 个 | ✅ 完成 |
| Repository 接口 | 8 个 | ✅ 完成 |
| UseCases | 8 个 | ✅ 完成（核心用例） |

**Entities:**
- VideoEntity, DoubanEntity, SiteEntity, LiveEntity
- SubscriptionEntity, PlayRecordEntity, FavoriteEntity, CategoryEntity

**Repository 接口:**
- VideoRepository, DoubanRepository, SiteRepository, LiveRepository
- SubscriptionRepository, ConfigRepository, HistoryRepository, FavoriteRepository

**UseCases:**
- SearchVideosUseCase, SearchAllSourcesUseCase, GetVideoDetailUseCase
- GetDoubanDetailUseCase, GetDoubanListUseCase
- GetSitesUseCase, GetThemeModeUseCase, SetThemeModeUseCase

### 3. Data 层 ✅

| 类型 | 数量 | 状态 |
|------|------|------|
| DTOs | 3 个 | ✅ 完成 |
| Mappers | 3 个 | ✅ 完成 |
| DataSources | 3 个 | ✅ 完成 |
| Repository 实现 | 4 个 | ✅ 完成（核心实现） |

**DTOs:** VideoDto, DoubanDto, SiteDto
**Mappers:** VideoMapper, DoubanMapper, SiteMapper
**DataSources:** CmsRemoteDataSource, DoubanRemoteDataSource, PrefsLocalDataSource
**Repository 实现:** VideoRepositoryImpl, DoubanRepositoryImpl, SiteRepositoryImpl, ConfigRepositoryImpl

### 4. Presentation 层 ✅

| 模块 | 状态 | 说明 |
|------|------|------|
| Router | ✅ 完成 | app_router.dart + app_routes.dart |
| Components | ✅ 完成 | 导出文件保持兼容 |
| Views | ✅ 完成 | 导出文件保持兼容 |
| ViewModels | ✅ 完成 | 导出文件保持兼容 |

### 5. 依赖注入 ✅

- `lib/injection.dart` - 统一的 Provider 注册中心

### 6. 应用入口 ✅

- `lib/main.dart` - 简化为初始化逻辑
- `lib/app.dart` - App Widget + 窗口管理

---

## 渐进式迁移策略

### 当前状态：双轨并行

```
lib/
├── [NEW] core/           # 新架构基础设施
├── [NEW] domain/         # 新架构领域层
├── [NEW] data/           # 新架构数据层
├── [NEW] presentation/   # 新架构表现层
│   ├── router/           # ✅ 已迁移
│   ├── components/       # 📦 导出文件 → widgets/
│   ├── views/            # 📦 导出文件 → pages/
│   └── viewmodels/       # 📦 导出文件 → providers/
│
├── [OLD] models/         # 仍在使用（通过导出文件）
├── [OLD] pages/          # 仍在使用（通过导出文件）
├── [OLD] providers/      # 仍在使用（通过导出文件）
├── [OLD] services/       # 仍在使用（直接引用）
└── [OLD] widgets/        # 仍在使用（通过导出文件）
```

### 导出文件机制

```dart
// lib/presentation/views/index.dart
export '../../pages/home.dart';
export '../../pages/explore.dart';
// ... 其他页面

// lib/presentation/components/common/index.dart
export '../../widgets/zen_ui.dart';
export '../../widgets/edit_dialog.dart';
// ... 其他组件

// lib/presentation/viewmodels/index.dart
export '../../providers/settings_provider.dart';
export '../../providers/history_provider.dart';
```

这种设计允许：
1. **新代码**使用新的导入路径（如 `presentation/views/home/home_view.dart`）
2. **旧代码**继续使用旧的导入路径（如 `pages/home.dart`）
3. **逐步迁移** - 可以逐个文件迁移，不影响其他部分

---

## 下一步迁移指南

### Phase 1: 迁移单个模块（示例）

选择一个相对独立的模块进行完整迁移测试，例如 **搜索模块**：

#### 步骤 1: 创建新的 ViewModel

```dart
// lib/presentation/views/search/search_viewmodel.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/usecases/video/search_videos_usecase.dart';
import '../../../domain/entities/video_entity.dart';

class SearchViewModel extends Notifier<AsyncValue<List<VideoEntity>>> {
  late final SearchVideosUseCase _searchUseCase;

  @override
  AsyncValue<List<VideoEntity>> build() {
    _searchUseCase = ref.read(searchVideosUseCaseProvider);
    return const AsyncData([]);
  }

  Future<void> search(String query, String sourceKey) async {
    state = const AsyncLoading();
    try {
      final results = await _searchUseCase.execute(
        query: query,
        sourceKey: sourceKey,
      );
      state = AsyncData(results);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

final searchViewModelProvider = NotifierProvider<SearchViewModel, AsyncValue<List<VideoEntity>>>(
  SearchViewModel.new,
);
```

#### 步骤 2: 移动 View 文件

```bash
# 复制文件
cp lib/pages/search.dart lib/presentation/views/search/search_view.dart

# 更新导入路径
# 将 import '../models/...' 改为 import '../../../domain/entities/...'
# 将 import '../services/...' 改为使用 ViewModel
```

#### 步骤 3: 更新路由

```dart
// lib/presentation/router/app_router.dart
import '../views/search/search_view.dart';

GoRoute(
  path: AppRoutes.search,
  pageBuilder: (context, state) => MaterialPage(
    child: const SearchView(),
  ),
),
```

#### 步骤 4: 删除旧文件

确认新功能正常后，删除 `lib/pages/search.dart`。

### Phase 2: 批量迁移

按以下顺序迁移其他模块：
1. **Components** (widgets/) - 低风险，纯 UI
2. **Simple Views** (home, explore) - 中等复杂度
3. **Complex Views** (video_detail, settings) - 高复杂度
4. **ViewModels** (providers/) - 最后迁移，因为依赖最多

### Phase 3: 清理

1. 删除所有导出文件（index.dart）
2. 删除空的旧目录
3. 更新剩余导入路径
4. 运行 `flutter analyze` 确保无错误

---

## 验证编译

```bash
# 检查编译错误
flutter analyze

# 运行应用
flutter run

# 运行测试（如果有）
flutter test
```

---

## 常见问题

### Q: 为什么保留旧目录？
A: 渐进式迁移策略允许逐步验证每个模块的迁移，降低风险。旧目录通过导出文件保持兼容，确保应用功能不受影响。

### Q: 何时可以删除旧目录？
A: 当所有文件都迁移到新位置且功能验证通过后，可以安全删除旧目录和导出文件。

### Q: 如何处理循环依赖？
A: Clean Architecture 的单向依赖规则（Presentation → Domain ← Data）天然避免循环依赖。如果遇到问题，检查是否有违反依赖规则的情况。

### Q: 新的 UseCases 如何使用？
A: 在 ViewModel 中通过 Riverpod Provider 获取 UseCase 实例：
```dart
final searchUseCase = ref.read(searchVideosUseCaseProvider);
final results = await searchUseCase.execute(query: query, sourceKey: key);
```

---

## 总结

当前已完成 Clean Architecture 基础架构的搭建，包括：
- ✅ 完整的三层架构目录结构
- ✅ Domain 层（Entities + Repositories + UseCases）
- ✅ Data 层（DTOs + Mappers + DataSources + Repository 实现）
- ✅ Presentation 层框架（Router + 导出文件）
- ✅ 依赖注入配置
- ✅ 渐进式迁移机制

后续可以根据需要逐步迁移具体模块，每次迁移后进行功能验证，确保应用稳定性。
