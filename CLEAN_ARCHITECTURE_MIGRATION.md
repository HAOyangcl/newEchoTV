# EchoTV Clean Architecture 重构说明

## 概述

本次重构基于 **Clean Architecture（整洁架构）** 和 **MVVM 模式**，对 EchoTV 项目进行了目录结构和代码组织的优化。重构采用**渐进式迁移策略**，新旧代码共存，确保应用功能不受影响。

---

## 新架构分层

```
┌─────────────────────────────────────────────┐
│          PRESENTATION LAYER                  │
│  Views → ViewModels (Riverpod Providers)    │
│         ↓ calls UseCases                    │
├─────────────────────────────────────────────┤
│            DOMAIN LAYER                      │
│  Entities ← UseCases → Repository Interfaces│
│         ↑ implements                        │
├─────────────────────────────────────────────┤
│             DATA LAYER                       │
│  Repository Impl → DataSources → DTOs       │
└─────────────────────────────────────────────┘
```

### 依赖规则
- **单向依赖**: Presentation → Domain ← Data
- **Domain 层零依赖**: 不依赖任何外部框架（纯 Dart）
- **DTO-Entity 隔离**: DTO 只在 Data 层流通，Presentation 层只看到 Entity

---

## 目录结构

### 已创建的新目录

```
lib/
├── main.dart                          # 应用入口（简化）
├── app.dart                           # App Widget + 窗口管理
├── injection.dart                     # 依赖注入中心
├── main_layout_export.dart            # 向后兼容导出
│
├── core/                              # 跨层通用基础设施
│   ├── theme/
│   │   └── app_theme.dart             # Zen 主题系统
│   ├── constants/
│   │   ├── app_constants.dart         # 应用常量
│   │   └── storage_keys.dart          # SharedPreferences 键名
│   └── network/
│       └── dio_client.dart            # Dio 客户端工厂
│
├── domain/                            # 领域层（纯 Dart）
│   ├── entities/                      # 核心业务对象（8个）
│   │   ├── video_entity.dart
│   │   ├── douban_entity.dart
│   │   ├── site_entity.dart
│   │   ├── live_entity.dart
│   │   ├── subscription_entity.dart
│   │   ├── play_record_entity.dart
│   │   ├── favorite_entity.dart
│   │   └── category_entity.dart
│   │
│   ├── repositories/                  # 仓库接口（8个）
│   │   ├── video_repository.dart
│   │   ├── douban_repository.dart
│   │   ├── site_repository.dart
│   │   ├── live_repository.dart
│   │   ├── subscription_repository.dart
│   │   ├── config_repository.dart
│   │   ├── history_repository.dart
│   │   └── favorite_repository.dart
│   │
│   └── usecases/                      # 业务用例
│       ├── video/
│       │   ├── search_videos_usecase.dart
│       │   ├── search_all_sources_usecase.dart
│       │   └── get_video_detail_usecase.dart
│       ├── douban/
│       │   ├── get_douban_detail_usecase.dart
│       │   └── get_douban_list_usecase.dart
│       ├── site/
│       │   └── get_sites_usecase.dart
│       └── config/
│           ├── get_theme_mode_usecase.dart
│           └── set_theme_mode_usecase.dart
│
├── data/                              # 数据层
│   ├── models/                        # DTOs
│   │   ├── video_dto.dart
│   │   ├── douban_dto.dart
│   │   ├── site_dto.dart
│   │   └── mappers/
│   │       ├── video_mapper.dart
│   │       ├── douban_mapper.dart
│   │       └── site_mapper.dart
│   │
│   ├── repositories/                  # 仓库实现
│   │   ├── video_repository_impl.dart
│   │   ├── douban_repository_impl.dart
│   │   ├── site_repository_impl.dart
│   │   └── config_repository_impl.dart
│   │
│   └── datasources/                   # 数据源
│       ├── remote/
│       │   ├── cms_remote_datasource.dart
│       │   └── douban_remote_datasource.dart
│       └── local/
│           └── prefs_local_datasource.dart
│
└── presentation/                      # 表现层
    ├── router/                        # 路由配置
    │   ├── app_router.dart
    │   └── app_routes.dart
    └── components/
        └── layout/
            └── terms_gate.dart        # 协议门禁组件
```

### 保留的旧目录（向后兼容）

```
lib/
├── models/                            # 原有模型（仍在使用）
├── pages/                             # 原有页面（仍在使用）
├── providers/                         # 原有 Provider（仍在使用）
├── services/                          # 原有服务（仍在使用）
└── widgets/                           # 原有组件（仍在使用）
```

---

## 关键设计

### 1. Entity vs DTO

**Entity（领域实体）** - `domain/entities/`
```dart
// 纯净的业务对象，无框架依赖
class VideoEntity {
  final String id;
  final String title;
  // ...
  const VideoEntity({...});
}
```

**DTO（数据传输对象）** - `data/models/`
```dart
// 映射 API 响应结构
class VideoDto {
  final String vodId;
  final String vodName;
  // ...
  factory VideoDto.fromJson(Map<String, dynamic> json) {...}
}
```

**Mapper（转换器）** - `data/models/mappers/`
```dart
class VideoMapper {
  static VideoEntity toEntity(VideoDto dto, String sourceKey, String sourceName) {...}
}
```

### 2. Repository 模式

**接口** - `domain/repositories/`
```dart
abstract class VideoRepository {
  Future<List<VideoEntity>> search({...});
  Future<VideoEntity?> getDetail({...});
}
```

**实现** - `data/repositories/`
```dart
class VideoRepositoryImpl implements VideoRepository {
  final CmsRemoteDataSource _remoteDataSource;
  final SiteRepository _siteRepository;
  
  @override
  Future<List<VideoEntity>> search({...}) async {
    // 调用 DataSource → 获取 DTO → 转换为 Entity
  }
}
```

### 3. UseCase 模式

```dart
class SearchVideosUseCase {
  final VideoRepository _repository;
  
  SearchVideosUseCase(this._repository);
  
  Future<List<VideoEntity>> execute({
    required String query,
    required String sourceKey,
  }) async {
    // 参数验证、业务逻辑编排
    return _repository.search(query: query, sourceKey: sourceKey);
  }
}
```

### 4. 依赖注入

```dart
// lib/injection.dart

// Data Sources
final cmsRemoteDataSourceProvider = Provider<CmsRemoteDataSource>((ref) {
  return CmsRemoteDataSource(null);
});

// Repositories
final videoRepositoryProvider = Provider<VideoRepository>((ref) {
  return VideoRepositoryImpl(
    remoteDataSource: ref.watch(cmsRemoteDataSourceProvider),
    siteRepository: ref.watch(siteRepositoryProvider),
  );
});

// UseCases
final searchVideosUseCaseProvider = Provider<SearchVideosUseCase>((ref) {
  return SearchVideosUseCase(ref.watch(videoRepositoryProvider));
});
```

---

## 数据流示例：视频搜索

```
用户输入搜索关键词
    ↓
SearchPage (pages/search.dart) - 现有 UI
    ↓ 调用（未来迁移到 ViewModel）
SearchViewModel (待创建)
    ↓ executes
SearchVideosUseCase (domain/usecases/video/)
    ↓ calls
VideoRepository interface (domain/repositories/)
    ↓ implemented by
VideoRepositoryImpl (data/repositories/)
    ↓ calls
CmsRemoteDataSource (data/datasources/remote/)
    ↓ HTTP request
CMS API
    ↓ returns JSON
VideoDto (data/models/)
    ↓ mapped by
VideoMapper (data/models/mappers/)
    ↓ converts to
VideoEntity (domain/entities/)
    ↓ returns to
ViewModel updates state
    ↓ notifies
UI rebuilds
```

---

## 渐进式迁移策略

### 当前状态（Phase 1 完成）

- ✅ 新目录结构已创建
- ✅ Core 基础设施已完成
- ✅ Domain 层（Entities + Repositories + UseCases）已完成
- ✅ Data 层（DTOs + Mappers + DataSources + Repositories）已完成
- ✅ 依赖注入配置已完成
- ✅ 路由配置已迁移
- ✅ 应用入口已更新

### 下一步（可选）

如需继续完成迁移，可以按以下顺序进行：

1. **迁移 Components** (`widgets/` → `presentation/components/`)
   - 移动 UI 组件文件
   - 更新 import 路径

2. **迁移 Views** (`pages/` → `presentation/views/`)
   - 按模块组织页面
   - 为每个页面创建对应的 ViewModel

3. **迁移 ViewModels** (`providers/` → `presentation/viewmodels/`)
   - 拆分 settings_provider.dart 为多个 ViewModel
   - 使用新的 UseCases 替代直接调用 Services

4. **清理旧代码**
   - 删除旧的 models/, pages/, providers/, services/, widgets/ 目录
   - 移除 main_layout_export.dart

---

## 验证编译

```bash
# 检查编译错误
flutter analyze

# 运行应用
flutter run
```

---

## 预期收益

| 维度 | 重构前 | 重构后 |
|------|--------|--------|
| **可测试性** | Services 难以 Mock | UseCases 可独立单元测试 |
| **可维护性** | API 变更影响多处 | 只需修改 DTO 和 Mapper |
| **可扩展性** | 添加数据源需改 Service | 实现新 Repository 即可 |
| **代码复用** | 业务逻辑分散 | UseCases 可跨 ViewModel 复用 |
| **技术栈替换** | 换 Dio 影响全局 | 只需修改 Data 层 |

---

## 注意事项

1. **Domain 层零依赖**: Entity 不能导入 `flutter/material.dart`
2. **单向依赖**: Presentation → Domain ← Data，不可反向
3. **DTO-Entity 隔离**: Presentation 层只能看到 Entity
4. **ViewModel 职责**: 只负责 UI 状态管理和 UseCase 调用
