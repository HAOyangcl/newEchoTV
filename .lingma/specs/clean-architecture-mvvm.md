# EchoTV Clean Architecture + MVVM 重构方案

## Context

### 背景
EchoTV 是一个基于 Flutter 的全平台影视聚合客户端，采用 Zen-iOS 设计风格。当前代码库使用扁平化的目录结构（`models/`, `pages/`, `providers/`, `services/`, `widgets/`），随着功能增长，出现了以下问题：

1. **职责混乱**：Services 层同时包含业务逻辑和数据访问代码，违反单一职责原则
2. **依赖方向不明**：Pages 直接依赖 Services，Providers 也依赖 Services，形成网状依赖
3. **模型分层不清**：数据模型既用于 API 序列化又用于 UI 展示，数据结构变更影响面大
4. **可测试性差**：业务逻辑与框架耦合，难以进行单元测试

### 目标
通过引入 Clean Architecture 三层架构（Presentation → Domain ← Data）和 MVVM 模式，实现：
- 清晰的职责分离和单向依赖
- 高可测试性和可维护性
- 技术栈替换不影响业务逻辑
- 为未来功能扩展提供坚实基础

### 约束条件
- **仅重构目录结构**：保持现有业务逻辑不变，不引入新的功能或破坏性改动
- **Riverpod 在 Presentation 层**：Provider 作为 ViewModel 的实现方式
- **渐进式迁移**：支持新旧代码共存，降低迁移风险

---

## Architecture Overview

### 三层架构

```
┌─────────────────────────────────────────────┐
│          PRESENTATION LAYER                  │
│  Views (Pages) → ViewModels (Providers)     │
│         ↓ calls UseCases                    │
├─────────────────────────────────────────────┤
│            DOMAIN LAYER                      │
│  Entities ← UseCases → Repository Interfaces│
│         ↑ implements                        │
├─────────────────────────────────────────────┤
│             DATA LAYER                       │
│  Repository Impl → DataSources → DTOs       │
└─────────────────────────────────────────────┘

依赖规则: Presentation → Domain ← Data (单向)
Domain 层不依赖任何外部框架（纯 Dart）
```

---

## New Directory Structure

```
lib/
├── main.dart                                    # 应用入口（保留初始化逻辑）
├── app.dart                                     # [新增] App widget、路由配置、TermsGate
├── injection.dart                               # [新增] 依赖注入中心

├── core/                                        # 跨层通用基础设施
│   ├── theme/
│   │   └── app_theme.dart                       # 原 core/theme.dart
│   ├── constants/
│   │   ├── app_constants.dart                   # [新增] 超时时间、分页大小等
│   │   └── storage_keys.dart                    # [新增] SharedPreferences 键名
│   ├── utils/
│   │   ├── json_utils.dart                      # [新增] JSON 解析工具
│   │   └── url_utils.dart                       # [新增] URL 处理（豆瓣代理等）
│   ├── errors/
│   │   ├── exceptions.dart                      # [新增] 自定义异常
│   │   └── failures.dart                        # [新增] Failure 类型（可选）
│   └── network/
│       └── dio_client.dart                      # [新增] Dio 单例配置

├── domain/                                      # [新增] 领域层（纯 Dart）
│   ├── entities/                                # 核心业务对象
│   │   ├── video_entity.dart                    # VideoDetail 纯净版
│   │   ├── douban_entity.dart                   # DoubanSubject 纯净版
│   │   ├── site_entity.dart                     # SiteConfig 纯净版
│   │   ├── live_entity.dart                     # LiveSource 纯净版
│   │   ├── subscription_entity.dart             # Subscription 纯净版
│   │   ├── play_record_entity.dart              # PlayRecord 纯净版
│   │   ├── favorite_entity.dart                 # Favorite 纯净版
│   │   └── category_entity.dart                 # CustomCategory 纯净版
│   │
│   ├── repositories/                            # 仓库接口（抽象）
│   │   ├── video_repository.dart                # 视频搜索/详情接口
│   │   ├── douban_repository.dart               # 豆瓣数据接口
│   │   ├── site_repository.dart                 # 站点配置接口
│   │   ├── live_repository.dart                 # 直播源接口
│   │   ├── subscription_repository.dart         # 订阅管理接口
│   │   ├── config_repository.dart               # 配置存储接口
│   │   ├── history_repository.dart              # 播放历史接口
│   │   └── favorite_repository.dart             # 收藏接口
│   │
│   └── usecases/                                # 业务用例
│       ├── video/
│       │   ├── search_videos_usecase.dart       # 搜索视频
│       │   ├── get_video_detail_usecase.dart    # 获取视频详情
│       │   └── search_all_sources_usecase.dart  # 全源搜索
│       ├── douban/
│       │   ├── get_douban_detail_usecase.dart   # 获取豆瓣详情
│       │   ├── get_douban_list_usecase.dart     # 获取豆瓣列表
│       │   └── search_douban_usecase.dart       # 搜索豆瓣
│       ├── site/
│       │   ├── get_sites_usecase.dart           # 获取站点列表
│       │   ├── save_sites_usecase.dart          # 保存站点
│       │   └── toggle_site_usecase.dart         # 切换站点状态
│       ├── live/
│       │   ├── get_live_sources_usecase.dart    # 获取直播源
│       │   └── save_live_sources_usecase.dart   # 保存直播源
│       ├── subscription/
│       │   ├── sync_subscription_usecase.dart   # 同步订阅
│       │   ├── refresh_subscription_usecase.dart# 刷新订阅
│       │   └── get_subscriptions_usecase.dart   # 获取订阅列表
│       ├── config/
│       │   ├── get_theme_mode_usecase.dart      # 获取主题
│       │   ├── set_theme_mode_usecase.dart      # 设置主题
│       │   ├── get_teenage_mode_usecase.dart    # 获取青少年模式
│       │   ├── set_teenage_mode_usecase.dart    # 设置青少年模式
│       │   ├── get_ad_block_config_usecase.dart # 获取广告拦截配置
│       │   └── set_ad_block_config_usecase.dart # 设置广告拦截配置
│       └── history/
│           ├── get_history_usecase.dart         # 获取历史记录
│           ├── save_history_usecase.dart        # 保存历史记录
│           └── clear_history_usecase.dart       # 清空历史

├── data/                                        # [新增] 数据层
│   ├── models/                                  # DTOs（数据传输对象）
│   │   ├── video_dto.dart                       # CMS API 响应结构
│   │   ├── douban_dto.dart                      # 豆瓣 API 响应结构
│   │   ├── site_dto.dart                        # 站点配置 DTO
│   │   └── mappers/
│   │       ├── video_mapper.dart                # VideoDTO ↔ VideoEntity
│   │       ├── douban_mapper.dart               # DoubanDTO ↔ DoubanEntity
│   │       └── site_mapper.dart                 # SiteDTO ↔ SiteEntity
│   │
│   ├── repositories/                            # 仓库实现
│   │   ├── video_repository_impl.dart           # 实现 VideoRepository
│   │   ├── douban_repository_impl.dart          # 实现 DoubanRepository
│   │   ├── site_repository_impl.dart            # 实现 SiteRepository
│   │   ├── live_repository_impl.dart            # 实现 LiveRepository
│   │   ├── subscription_repository_impl.dart    # 实现 SubscriptionRepository
│   │   ├── config_repository_impl.dart          # 实现 ConfigRepository
│   │   ├── history_repository_impl.dart         # 实现 HistoryRepository
│   │   └── favorite_repository_impl.dart        # 实现 FavoriteRepository
│   │
│   ├── datasources/                             # 数据源
│   │   ├── remote/
│   │   │   ├── cms_remote_datasource.dart       # CMS API 调用（原 CmsService）
│   │   │   ├── douban_remote_datasource.dart    # 豆瓣 API 调用（原 DoubanService）
│   │   │   ├── subscription_remote_datasource.dart # 订阅下载
│   │   │   └── update_remote_datasource.dart    # 版本检查 API
│   │   └── local/
│   │       └── prefs_local_datasource.dart      # SharedPreferences 封装（原 ConfigService）
│   │
│   └── services/                                # [保留] 底层技术服务
│       ├── ad_block_service.dart                # HTTP 代理服务
│       ├── video_quality_service.dart           # 视频质量检测
│       └── source_optimizer_service.dart        # 源优化

├── presentation/                                # [新增] 表现层
│   ├── views/                                   # 页面（原 pages/）
│   │   ├── home/
│   │   │   ├── home_view.dart                   # 原 home.dart
│   │   │   └── home_viewmodel.dart              # Home ViewModel
│   │   ├── explore/
│   │   │   ├── explore_view.dart                # 原 explore.dart
│   │   │   └── explore_viewmodel.dart
│   │   ├── video_detail/
│   │   │   ├── video_detail_view.dart           # 原 video_detail.dart
│   │   │   └── video_detail_viewmodel.dart
│   │   ├── search/
│   │   │   ├── search_view.dart                 # 原 search.dart
│   │   │   └── search_viewmodel.dart
│   │   ├── live/
│   │   │   ├── live_view.dart                   # 原 live.dart
│   │   │   └── live_viewmodel.dart
│   │   ├── settings/
│   │   │   ├── settings_view.dart               # 原 settings.dart
│   │   │   └── settings_viewmodel.dart
│   │   ├── play/
│   │   │   └── play_view.dart                   # 原 play.dart
│   │   └── manage/
│   │       ├── source_manage_view.dart          # 原 source_manage.dart
│   │       ├── live_manage_view.dart            # 原 live_manage.dart
│   │       ├── category_manage_view.dart        # 原 category_manage.dart
│   │       └── subscription_manage_view.dart    # 原 subscription_manage.dart
│   │
│   ├── viewmodels/                              # 全局 ViewModels（原 providers/）
│   │   ├── theme_viewmodel.dart                 # ThemeModel
│   │   ├── history_viewmodel.dart               # HistoryNotifier
│   │   ├── teenage_mode_viewmodel.dart          # TeenageModeModel
│   │   ├── aggregate_search_viewmodel.dart      # AggregateSearchModel
│   │   ├── filtered_keywords_viewmodel.dart     # FilteredKeywordsModel
│   │   ├── player_volume_viewmodel.dart         # PlayerVolumeModel
│   │   ├── ad_block_enabled_viewmodel.dart      # AdBlockEnabledModel
│   │   ├── ad_block_keywords_viewmodel.dart     # AdBlockKeywordsModel
│   │   └── ad_block_whitelist_viewmodel.dart    # AdBlockWhitelistModel
│   │
│   ├── components/                              # UI 组件（原 widgets/）
│   │   ├── layout/
│   │   │   ├── main_layout.dart                 # 主布局
│   │   │   └── terms_gate.dart                  # 协议门禁（从 main.dart 提取）
│   │   ├── video/
│   │   │   ├── video_player.dart                # 播放器组件
│   │   │   ├── video_controls.dart              # 播放控制
│   │   │   └── cover_image.dart                 # 封面图
│   │   ├── common/
│   │   │   ├── zen_ui.dart                      # Zen 风格组件
│   │   │   ├── edit_dialog.dart                 # 编辑对话框
│   │   │   ├── category_selector.dart           # 分类选择器
│   │   │   └── douban_selector.dart             # 豆瓣选择器
│   │   └── feedback/                            # [新增] 反馈组件
│   │       ├── loading_overlay.dart             # 加载遮罩
│   │       └── error_banner.dart                # 错误提示
│   │
│   └── router/                                  # [新增] 路由配置
│       ├── app_router.dart                      # GoRouter 配置
│       ├── app_routes.dart                      # 路由路径常量
│       └── route_transitions.dart               # 页面过渡动画
```

---

## File Migration Map

### Core Files

| Original Path | New Path | Action |
|---------------|----------|--------|
| `lib/core/theme.dart` | `lib/core/theme/app_theme.dart` | Move |
| `lib/main.dart` | `lib/main.dart` + `lib/app.dart` | Split |

### Models → Domain Entities + Data DTOs

| Original Path | New Paths | Action |
|---------------|-----------|--------|
| `lib/models/site.dart` | `lib/domain/entities/video_entity.dart`<br>`lib/domain/entities/site_entity.dart`<br>`lib/data/models/video_dto.dart`<br>`lib/data/models/mappers/video_mapper.dart` | Split |
| `lib/models/movie.dart` | `lib/domain/entities/douban_entity.dart`<br>`lib/data/models/douban_dto.dart`<br>`lib/data/models/mappers/douban_mapper.dart` | Split |
| `lib/models/live.dart` | `lib/domain/entities/live_entity.dart`<br>`lib/data/models/live_dto.dart` | Split |
| `lib/models/subscription.dart` | `lib/domain/entities/subscription_entity.dart`<br>`lib/data/models/subscription_dto.dart` | Split |

### Pages → Presentation Views

| Original Path | New Path | Action |
|---------------|----------|--------|
| `lib/pages/home.dart` | `lib/presentation/views/home/home_view.dart` | Move |
| `lib/pages/explore.dart` | `lib/presentation/views/explore/explore_view.dart` | Move |
| `lib/pages/video_detail.dart` | `lib/presentation/views/video_detail/video_detail_view.dart` | Move |
| `lib/pages/search.dart` | `lib/presentation/views/search/search_view.dart` | Move |
| `lib/pages/live.dart` | `lib/presentation/views/live/live_view.dart` | Move |
| `lib/pages/settings.dart` | `lib/presentation/views/settings/settings_view.dart` | Move |
| `lib/pages/play.dart` | `lib/presentation/views/play/play_view.dart` | Move |
| `lib/pages/source_manage.dart` | `lib/presentation/views/manage/source_manage_view.dart` | Move |
| `lib/pages/live_manage.dart` | `lib/presentation/views/manage/live_manage_view.dart` | Move |
| `lib/pages/category_manage.dart` | `lib/presentation/views/manage/category_manage_view.dart` | Move |
| `lib/pages/subscription_manage.dart` | `lib/presentation/views/manage/subscription_manage_view.dart` | Move |

### Providers → Presentation ViewModels

| Original Path | New Path | Action |
|---------------|----------|--------|
| `lib/providers/settings_provider.dart` | `lib/presentation/viewmodels/theme_viewmodel.dart`<br>`lib/presentation/viewmodels/teenage_mode_viewmodel.dart`<br>`lib/presentation/viewmodels/ad_block_*_viewmodel.dart` | Split |
| `lib/providers/history_provider.dart` | `lib/presentation/viewmodels/history_viewmodel.dart` | Move |

### Services → Data Layer

| Original Path | New Paths | Action |
|---------------|-----------|--------|
| `lib/services/cms_service.dart` | `lib/data/datasources/remote/cms_remote_datasource.dart`<br>`lib/data/repositories/video_repository_impl.dart`<br>`lib/domain/usecases/video/search_videos_usecase.dart` | Split |
| `lib/services/douban_service.dart` | `lib/data/datasources/remote/douban_remote_datasource.dart`<br>`lib/data/repositories/douban_repository_impl.dart`<br>`lib/domain/usecases/douban/get_douban_detail_usecase.dart` | Split |
| `lib/services/config_service.dart` | `lib/data/datasources/local/prefs_local_datasource.dart`<br>`lib/data/repositories/config_repository_impl.dart`<br>`lib/domain/repositories/config_repository.dart` | Split |
| `lib/services/subscription_service.dart` | `lib/data/datasources/remote/subscription_remote_datasource.dart`<br>`lib/data/repositories/subscription_repository_impl.dart`<br>`lib/domain/usecases/subscription/sync_subscription_usecase.dart` | Split |
| `lib/services/live_service.dart` | `lib/data/datasources/remote/live_remote_datasource.dart`<br>`lib/data/repositories/live_repository_impl.dart` | Split |
| `lib/services/match_service.dart` | `lib/domain/usecases/video/match_resources_usecase.dart` | Convert |
| `lib/services/update_service.dart` | `lib/data/datasources/remote/update_remote_datasource.dart`<br>`lib/domain/usecases/config/check_update_usecase.dart` | Split |
| `lib/services/ad_block_service.dart` | `lib/data/services/ad_block_service.dart` | Move |
| `lib/services/video_quality_service.dart` | `lib/data/services/video_quality_service.dart` | Move |
| `lib/services/source_optimizer_service.dart` | `lib/data/services/source_optimizer_service.dart` | Move |

### Widgets → Presentation Components

| Original Path | New Path | Action |
|---------------|----------|--------|
| `lib/widgets/main_layout.dart` | `lib/presentation/components/layout/main_layout.dart` | Move |
| `lib/widgets/video_player.dart` | `lib/presentation/components/video/video_player.dart` | Move |
| `lib/widgets/video_controls.dart` | `lib/presentation/components/video/video_controls.dart` | Move |
| `lib/widgets/cover_image.dart` | `lib/presentation/components/video/cover_image.dart` | Move |
| `lib/widgets/zen_ui.dart` | `lib/presentation/components/common/zen_ui.dart` | Move |
| `lib/widgets/edit_dialog.dart` | `lib/presentation/components/common/edit_dialog.dart` | Move |
| `lib/widgets/category_selector.dart` | `lib/presentation/components/common/category_selector.dart` | Move |
| `lib/widgets/douban_selector.dart` | `lib/presentation/components/common/douban_selector.dart` | Move |

---

## Example: Video Search Module

### Data Flow

```
User Input
    ↓
SearchView (presentation/views/search/search_view.dart)
    ↓ watches
SearchViewModel (presentation/viewmodels/search_viewmodel.dart)
    ↓ executes
SearchVideosUseCase (domain/usecases/video/search_videos_usecase.dart)
    ↓ calls
VideoRepository interface (domain/repositories/video_repository.dart)
    ↓ implemented by
VideoRepositoryImpl (data/repositories/video_repository_impl.dart)
    ↓ calls
CmsRemoteDataSource (data/datasources/remote/cms_remote_datasource.dart)
    ↓ HTTP request
CMS API
    ↓ returns JSON
VideoDTO (data/models/video_dto.dart)
    ↓ mapped by
VideoMapper (data/models/mappers/video_mapper.dart)
    ↓ converts to
VideoEntity (domain/entities/video_entity.dart)
    ↓ returns to
SearchViewModel updates state
    ↓ notifies
SearchView rebuilds UI
```

### Code Examples

#### Domain Layer - Entity

```dart
// lib/domain/entities/video_entity.dart
class VideoEntity {
  final String id;
  final String title;
  final String poster;
  final List<PlayGroupEntity> playGroups;
  final String sourceKey;
  final String sourceName;
  final String? year;
  final String? desc;
  final String? typeName;

  const VideoEntity({
    required this.id,
    required this.title,
    required this.poster,
    required this.playGroups,
    required this.sourceKey,
    required this.sourceName,
    this.year,
    this.desc,
    this.typeName,
  });
}

class PlayGroupEntity {
  final String name;
  final List<String> urls;
  final List<String> titles;

  const PlayGroupEntity({
    required this.name,
    required this.urls,
    required this.titles,
  });
}
```

#### Domain Layer - Repository Interface

```dart
// lib/domain/repositories/video_repository.dart
abstract class VideoRepository {
  Future<List<VideoEntity>> search({
    required String query,
    required String sourceKey,
    int page = 1,
  });

  Future<List<VideoEntity>> searchAll({
    required String query,
    required List<String> sourceKeys,
  });

  Future<VideoEntity?> getDetail({
    required String id,
    required String sourceKey,
  });
}
```

#### Domain Layer - UseCase

```dart
// lib/domain/usecases/video/search_videos_usecase.dart
class SearchVideosUseCase {
  final VideoRepository _repository;

  SearchVideosUseCase(this._repository);

  Future<List<VideoEntity>> execute({
    required String query,
    required String sourceKey,
    int page = 1,
  }) async {
    if (query.trim().isEmpty) {
      throw ArgumentError('Search query cannot be empty');
    }

    return _repository.search(
      query: query,
      sourceKey: sourceKey,
      page: page,
    );
  }
}
```

#### Data Layer - DTO

```dart
// lib/data/models/video_dto.dart
class VideoDto {
  final String vodId;
  final String vodName;
  final String vodPic;
  final String vodPlayFrom;
  final String vodPlayUrl;
  final String? vodYear;
  final String? vodContent;
  final String? typeName;

  VideoDto({
    required this.vodId,
    required this.vodName,
    required this.vodPic,
    required this.vodPlayFrom,
    required this.vodPlayUrl,
    this.vodYear,
    this.vodContent,
    this.typeName,
  });

  factory VideoDto.fromJson(Map<String, dynamic> json) {
    return VideoDto(
      vodId: json['vod_id']?.toString() ?? '',
      vodName: json['vod_name']?.toString() ?? '',
      vodPic: json['vod_pic']?.toString() ?? '',
      vodPlayFrom: json['vod_play_from']?.toString() ?? '',
      vodPlayUrl: json['vod_play_url']?.toString() ?? '',
      vodYear: json['vod_year']?.toString(),
      vodContent: json['vod_content']?.toString(),
      typeName: json['type_name']?.toString(),
    );
  }
}
```

#### Data Layer - Mapper

```dart
// lib/data/models/mappers/video_mapper.dart
class VideoMapper {
  static VideoEntity toEntity(
    VideoDto dto,
    String sourceKey,
    String sourceName,
  ) {
    return VideoEntity(
      id: dto.vodId,
      title: dto.vodName.trim(),
      poster: dto.vodPic,
      playGroups: _parsePlayGroups(dto.vodPlayFrom, dto.vodPlayUrl),
      sourceKey: sourceKey,
      sourceName: sourceName,
      year: dto.vodYear,
      desc: dto.vodContent?.replaceAll(RegExp(r'<[^>]*>'), '').trim(),
      typeName: dto.typeName,
    );
  }

  static List<PlayGroupEntity> _parsePlayGroups(String from, String url) {
    if (from.isEmpty || url.isEmpty) return [];

    final froms = from.split('\$\$\$');
    final urlsGroups = url.split('\$\$\$');
    final groups = <PlayGroupEntity>[];

    for (int i = 0; i < froms.length; i++) {
      if (i >= urlsGroups.length) break;

      final episodes = urlsGroups[i].split('#');
      final titles = <String>[];
      final urls = <String>[];

      for (var ep in episodes) {
        final parts = ep.split('\$');
        if (parts.length == 2) {
          titles.add(parts[0].trim());
          urls.add(parts[1].trim());
        } else if (parts.length == 1 && parts[0].isNotEmpty) {
          titles.add('正片');
          urls.add(parts[0].trim());
        }
      }

      if (urls.isNotEmpty) {
        groups.add(PlayGroupEntity(
          name: froms[i],
          urls: urls,
          titles: titles,
        ));
      }
    }

    // Select the longest play group
    if (groups.isNotEmpty) {
      groups.sort((a, b) => b.urls.length.compareTo(a.urls.length));
      return [groups.first];
    }

    return groups;
  }
}
```

#### Data Layer - Remote DataSource

```dart
// lib/data/datasources/remote/cms_remote_datasource.dart
class CmsRemoteDataSource {
  final Dio _dio;

  CmsRemoteDataSource(this._dio);

  Future<List<VideoDto>> search({
    required String apiUrl,
    required String query,
    int page = 1,
  }) async {
    final url = '$apiUrl?ac=videolist&wd=${Uri.encodeComponent(query)}&pg=$page';
    final response = await _dio.get(url);

    final data = _parseResponse(response.data);
    final listData = data['list'];

    if (listData == null) return [];

    final List list = _parseList(listData);
    return list.map((item) => VideoDto.fromJson(item)).toList();
  }

  Map<String, dynamic> _parseResponse(dynamic data) {
    if (data is String) {
      return jsonDecode(data);
    } else if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    throw FormatException('Invalid response format');
  }

  List _parseList(dynamic listData) {
    if (listData is String) {
      return jsonDecode(listData) as List;
    } else if (listData is List) {
      return listData;
    }
    return [];
  }
}
```

#### Data Layer - Repository Implementation

```dart
// lib/data/repositories/video_repository_impl.dart
class VideoRepositoryImpl implements VideoRepository {
  final CmsRemoteDataSource _remoteDataSource;
  final SiteRepository _siteRepository;

  VideoRepositoryImpl({
    required CmsRemoteDataSource remoteDataSource,
    required SiteRepository siteRepository,
  })  : _remoteDataSource = remoteDataSource,
        _siteRepository = siteRepository;

  @override
  Future<List<VideoEntity>> search({
    required String query,
    required String sourceKey,
    int page = 1,
  }) async {
    final sites = await _siteRepository.getSites();
    final site = sites.firstWhere((s) => s.key == sourceKey);

    final dtos = await _remoteDataSource.search(
      apiUrl: site.api,
      query: query,
      page: page,
    );

    return dtos
        .map((dto) => VideoMapper.toEntity(dto, site.key, site.name))
        .where((entity) => entity.playGroups.isNotEmpty)
        .toList();
  }

  @override
  Future<List<VideoEntity>> searchAll({
    required String query,
    required List<String> sourceKeys,
  }) async {
    final sites = await _siteRepository.getSites();
    final activeSites = sites.where((s) => sourceKeys.contains(s.key) && !s.disabled).toList();

    final results = await Future.wait(
      activeSites.map((site) async {
        try {
          final dtos = await _remoteDataSource.search(
            apiUrl: site.api,
            query: query,
            page: 1,
          );
          return dtos.map((dto) => VideoMapper.toEntity(dto, site.key, site.name)).toList();
        } catch (e) {
          return <VideoEntity>[];
        }
      }),
    );

    return results.expand((x) => x).where((v) => v.playGroups.isNotEmpty).toList();
  }

  @override
  Future<VideoEntity?> getDetail({
    required String id,
    required String sourceKey,
  }) async {
    final sites = await _siteRepository.getSites();
    final site = sites.firstWhere((s) => s.key == sourceKey);

    final url = '${site.api}?ac=videolist&ids=$id';
    final response = await _dio.get(url);

    final data = _parseResponse(response.data);
    final list = _parseList(data['list']);

    if (list.isEmpty) return null;

    final dto = VideoDto.fromJson(list[0]);
    return VideoMapper.toEntity(dto, site.key, site.name);
  }
}
```

#### Presentation Layer - ViewModel

```dart
// lib/presentation/viewmodels/search_viewmodel.dart
class SearchViewModel extends Notifier<AsyncValue<List<VideoEntity>>> {
  late final SearchVideosUseCase _searchUseCase;
  late final SearchAllSourcesUseCase _searchAllUseCase;

  @override
  AsyncValue<List<VideoEntity>> build() {
    _searchUseCase = ref.read(searchVideosUseCaseProvider);
    _searchAllUseCase = ref.read(searchAllSourcesUseCaseProvider);
    return const AsyncData([]);
  }

  Future<void> search({
    required String query,
    required String sourceKey,
    bool aggregate = false,
  }) async {
    state = const AsyncLoading();

    try {
      final results = aggregate
          ? await _searchAllUseCase.execute(query: query)
          : await _searchUseCase.execute(query: query, sourceKey: sourceKey);

      state = AsyncData(results);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  void clear() {
    state = const AsyncData([]);
  }
}

final searchViewModelProvider = NotifierProvider<SearchViewModel, AsyncValue<List<VideoEntity>>>(
  SearchViewModel.new,
);
```

#### Presentation Layer - View

```dart
// lib/presentation/views/search/search_view.dart
class SearchView extends ConsumerStatefulWidget {
  const SearchView({super.key});

  @override
  ConsumerState<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends ConsumerState<SearchView> {
  final _controller = TextEditingController();
  bool _aggregateSearch = true;

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchViewModelProvider);
    final viewModel = ref.read(searchViewModelProvider.notifier);

    return ZenScaffold(
      appBar: ZenSliverAppBar(title: '搜索'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: '输入关键词搜索...',
                suffixIcon: IconButton(
                  icon: const Icon(LucideIcons.search),
                  onPressed: () => viewModel.search(
                    query: _controller.text,
                    sourceKey: 'default',
                    aggregate: _aggregateSearch,
                  ),
                ),
              ),
              onSubmitted: (value) => viewModel.search(
                query: value,
                sourceKey: 'default',
                aggregate: _aggregateSearch,
              ),
            ),
          ),
          Expanded(
            child: searchState.when(
              data: (videos) => videos.isEmpty
                  ? const Center(child: Text('暂无结果'))
                  : ListView.builder(
                      itemCount: videos.length,
                      itemBuilder: (context, index) {
                        final video = videos[index];
                        return MovieCard(
                          title: video.title,
                          imageUrl: video.poster,
                          onTap: () => _navigateToDetail(video),
                        );
                      },
                    ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, st) => Center(child: Text('搜索失败: $error')),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToDetail(VideoEntity video) {
    context.push('/video_detail?id=${video.id}&source=${video.sourceKey}');
  }
}
```

#### Dependency Injection

```dart
// lib/injection.dart
// Dio Provider
final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 12),
    receiveTimeout: const Duration(seconds: 20),
    headers: {
      'User-Agent': 'Mozilla/5.0 ...',
      'Accept': 'application/json, text/plain, */*',
    },
  ));
});

// Data Sources
final cmsRemoteDataSourceProvider = Provider<CmsRemoteDataSource>((ref) {
  return CmsRemoteDataSource(ref.watch(dioProvider));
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

final searchAllSourcesUseCaseProvider = Provider<SearchAllSourcesUseCase>((ref) {
  return SearchAllSourcesUseCase(ref.watch(videoRepositoryProvider));
});

// ViewModels
final searchViewModelProvider = NotifierProvider<SearchViewModel, AsyncValue<List<VideoEntity>>>(
  SearchViewModel.new,
);
```

---

## Migration Strategy

### Phase 1: Infrastructure Setup (Day 1-2)
1. Create new directory structure
2. Move `core/` files to new locations
3. Create `DioClient`, constants, utilities
4. Define all Entity classes
5. Define all Repository interfaces

### Phase 2: Data Layer Migration (Day 3-5)
1. Create DTOs and Mappers
2. Migrate `ConfigService` → `ConfigRepository`
3. Migrate `CmsService` → `VideoRepository`
4. Migrate `DoubanService` → `DoubanRepository`
5. Write unit tests for data transformations

### Phase 3: Domain Layer Completion (Day 6-7)
1. Create all UseCases
2. Connect Repository interfaces with implementations
3. Verify Domain layer has no external dependencies

### Phase 4: Presentation Layer Migration (Day 8-11)
1. Migrate ViewModels (providers → viewmodels)
2. Migrate Views (pages → views)
3. Migrate Components (widgets → components)
4. Configure new router
5. Test each page functionality

### Phase 5: Cleanup & Optimization (Day 12)
1. Delete old files
2. Fix remaining imports
3. Run full test suite
4. Performance regression testing

### Compatibility Measures

**Dual-Track Approach**: During migration, old and new code coexist:

```dart
// lib/injection.dart - Export both old and new
export 'providers/settings_provider.dart'; // Legacy
export 'presentation/viewmodels/theme_viewmodel.dart'; // New

@Deprecated('Use themeViewModelProvider instead')
final legacyThemeProvider = themeModelProvider;
```

**Import Aliases**: Use export redirection for backward compatibility:

```dart
// lib/models/site.dart (temporary forwarding)
export '../domain/entities/video_entity.dart' show VideoEntity;
export '../domain/entities/site_entity.dart' show SiteEntity;
```

---

## Critical Principles

### Must Follow

1. **Domain Layer Zero Dependencies**
   - Entities cannot import `flutter/material.dart`
   - Repository interfaces cannot depend on Dio or SharedPreferences
   - UseCases only depend on Repository interfaces

2. **Unidirectional Dependency**
   ```
   Presentation → Domain ← Data
   ```
   - Data cannot depend on Presentation
   - Domain depends on nothing

3. **DTO-Entity Isolation**
   - DTOs only circulate within Data layer
   - Presentation layer only sees Entities

4. **ViewModel Responsibilities**
   - Only manage UI state and call UseCases
   - No business logic (that's in UseCases)
   - No direct DataSource access

### Testing Strategy

```
test/
├── unit/
│   ├── domain/
│   │   ├── entities/          # Entity tests
│   │   ├── usecases/          # UseCase tests (Mock Repositories)
│   │   └── repositories/      # Repository interface contract tests
│   └── data/
│       ├── models/            # DTO ↔ Entity conversion tests
│       ├── datasources/       # DataSource tests (Mock Dio/SharedPreferences)
│       └── repositories/      # Repository implementation tests
├── integration/
│   └── flows/                 # Complete business flow tests
└── widget/
    └── views/                 # UI component tests
```

---

## Verification

### Build Verification
```bash
# Check for compilation errors
flutter analyze

# Run tests
flutter test
```

### Functional Verification
1. **Home Page**: Load hot movies/TV shows from Douban
2. **Search**: Search across multiple video sources
3. **Video Detail**: Display video details and play episodes
4. **Settings**: Toggle theme, teenage mode, ad block
5. **History**: Save and restore playback progress
6. **Live**: Parse and play M3U streams

### Performance Checks
- App startup time should not increase
- Memory usage should remain stable
- Network request latency unchanged

---

## Expected Benefits

| Aspect | Before | After |
|--------|--------|-------|
| **Testability** | Services hard to Mock | UseCases easily unit-testable |
| **Maintainability** | API changes affect multiple layers | Only DTO and Mapper need updates |
| **Extensibility** | Adding data sources requires Service modification | Implement new Repository,上层无感知 |
| **Code Reuse** | Business logic scattered | UseCases reusable across ViewModels |
| **Tech Stack Swap** | Changing Dio affects entire app | Only Data layer modifications |
