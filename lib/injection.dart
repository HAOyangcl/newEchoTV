import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/datasources/local/prefs_local_datasource.dart';
import 'data/datasources/local/douban_cache_datasource.dart';
import 'data/datasources/remote/cms_remote_datasource.dart';
import 'data/datasources/remote/douban_remote_datasource.dart';
import 'data/repositories/video_repository_impl.dart';
import 'data/repositories/douban_repository_impl.dart';
import 'data/repositories/site_repository_impl.dart';
import 'data/repositories/config_repository_impl.dart';
import 'data/repositories/live_repository_impl.dart';
import 'data/repositories/subscription_repository_impl.dart';
import 'data/repositories/history_repository_impl.dart';
import 'data/repositories/favorite_repository_impl.dart';
import 'domain/repositories/video_repository.dart';
import 'domain/repositories/douban_repository.dart';
import 'domain/repositories/site_repository.dart';
import 'domain/repositories/config_repository.dart';
import 'domain/repositories/live_repository.dart';
import 'domain/repositories/subscription_repository.dart';
import 'domain/repositories/history_repository.dart';
import 'domain/repositories/favorite_repository.dart';
import 'domain/usecases/video/search_videos_usecase.dart';
import 'domain/usecases/video/search_all_sources_usecase.dart';
import 'domain/usecases/video/get_video_detail_usecase.dart';
import 'domain/usecases/douban/get_douban_detail_usecase.dart';
import 'domain/usecases/douban/get_douban_list_usecase.dart';
import 'domain/usecases/site/get_sites_usecase.dart';
import 'domain/usecases/config/get_theme_mode_usecase.dart';
import 'domain/usecases/config/set_theme_mode_usecase.dart';
import 'domain/usecases/live/get_live_sources_usecase.dart';
import 'domain/usecases/live/save_live_sources_usecase.dart';
import 'domain/usecases/live/parse_m3u_usecase.dart';
import 'domain/usecases/live/fetch_live_channels_usecase.dart';
import 'domain/usecases/subscription/get_subscriptions_usecase.dart';
import 'domain/usecases/subscription/add_subscription_usecase.dart';
import 'domain/usecases/subscription/delete_subscription_usecase.dart';
import 'domain/usecases/subscription/update_subscription_usecase.dart';
import 'domain/usecases/subscription/sync_subscription_usecase.dart';
import 'domain/usecases/subscription/check_auto_update_usecase.dart';
import 'domain/usecases/history/get_history_usecase.dart';
import 'domain/usecases/history/save_record_usecase.dart';
import 'domain/usecases/history/delete_record_usecase.dart';
import 'domain/usecases/history/clear_history_usecase.dart';
import 'domain/usecases/favorite/get_favorites_usecase.dart';
import 'domain/usecases/favorite/add_favorite_usecase.dart';
import 'domain/usecases/favorite/delete_favorite_usecase.dart';
import 'domain/usecases/favorite/is_favorited_usecase.dart';

// ===== Data Sources =====

final prefsLocalDataSourceProvider = FutureProvider<PrefsLocalDataSource>((ref) async {
  return await PrefsLocalDataSource.create();
});

final doubanCacheDataSourceProvider = FutureProvider<DoubanCacheDataSource>((ref) async {
  final prefsInstance = await SharedPreferences.getInstance();
  return DoubanCacheDataSource(prefsInstance);
});

final cmsRemoteDataSourceProvider = Provider<CmsRemoteDataSource>((ref) {
  return CmsRemoteDataSource(null); // 使用默认 Dio 实例
});

final doubanRemoteDataSourceProvider = Provider<DoubanRemoteDataSource>((ref) {
  return DoubanRemoteDataSource(null); // 使用默认 Dio 实例
});

// ===== Repositories =====

final configRepositoryProvider = FutureProvider<ConfigRepository>((ref) async {
  final dataSource = await ref.watch(prefsLocalDataSourceProvider.future);
  return ConfigRepositoryImpl(dataSource);
});

final siteRepositoryProvider = FutureProvider<SiteRepository>((ref) async {
  final dataSource = await ref.watch(prefsLocalDataSourceProvider.future);
  return SiteRepositoryImpl(dataSource);
});

final videoRepositoryProvider = FutureProvider<VideoRepository>((ref) async {
  return VideoRepositoryImpl(
    remoteDataSource: ref.watch(cmsRemoteDataSourceProvider),
    siteRepository: await ref.watch(siteRepositoryProvider.future),
  );
});

final doubanRepositoryProvider = FutureProvider<DoubanRepository>((ref) async {
  return DoubanRepositoryImpl(
    remoteDataSource: ref.watch(doubanRemoteDataSourceProvider),
    configRepository: await ref.watch(configRepositoryProvider.future),
    cacheDataSource: await ref.watch(doubanCacheDataSourceProvider.future),
  );
});

final liveRepositoryProvider = FutureProvider<LiveRepository>((ref) async {
  return LiveRepositoryImpl();
});

final subscriptionRepositoryProvider = FutureProvider<SubscriptionRepository>((ref) async {
  return SubscriptionRepositoryImpl();
});

final historyRepositoryProvider = FutureProvider<HistoryRepository>((ref) async {
  final dataSource = await ref.watch(prefsLocalDataSourceProvider.future);
  return HistoryRepositoryImpl(localDataSource: dataSource);
});

final favoriteRepositoryProvider = FutureProvider<FavoriteRepository>((ref) async {
  final dataSource = await ref.watch(prefsLocalDataSourceProvider.future);
  return FavoriteRepositoryImpl(localDataSource: dataSource);
});

// ===== UseCases =====

final searchVideosUseCaseProvider = FutureProvider<SearchVideosUseCase>((ref) async {
  return SearchVideosUseCase(await ref.watch(videoRepositoryProvider.future));
});

final searchAllSourcesUseCaseProvider = FutureProvider<SearchAllSourcesUseCase>((ref) async {
  return SearchAllSourcesUseCase(await ref.watch(videoRepositoryProvider.future));
});

final getVideoDetailUseCaseProvider = FutureProvider<GetVideoDetailUseCase>((ref) async {
  return GetVideoDetailUseCase(await ref.watch(videoRepositoryProvider.future));
});

final getDoubanDetailUseCaseProvider = FutureProvider<GetDoubanDetailUseCase>((ref) async {
  return GetDoubanDetailUseCase(await ref.watch(doubanRepositoryProvider.future));
});

final getDoubanListUseCaseProvider = FutureProvider<GetDoubanListUseCase>((ref) async {
  return GetDoubanListUseCase(await ref.watch(doubanRepositoryProvider.future));
});

final getSitesUseCaseProvider = FutureProvider<GetSitesUseCase>((ref) async {
  return GetSitesUseCase(await ref.watch(siteRepositoryProvider.future));
});

final getThemeModeUseCaseProvider = FutureProvider<GetThemeModeUseCase>((ref) async {
  return GetThemeModeUseCase(await ref.watch(configRepositoryProvider.future));
});

final setThemeModeUseCaseProvider = FutureProvider<SetThemeModeUseCase>((ref) async {
  return SetThemeModeUseCase(await ref.watch(configRepositoryProvider.future));
});

// ===== Live UseCases =====

final getLiveSourcesUseCaseProvider = FutureProvider<GetLiveSourcesUseCase>((ref) async {
  return GetLiveSourcesUseCase(await ref.watch(liveRepositoryProvider.future));
});

final saveLiveSourcesUseCaseProvider = FutureProvider<SaveLiveSourcesUseCase>((ref) async {
  return SaveLiveSourcesUseCase(await ref.watch(liveRepositoryProvider.future));
});

final parseM3UUseCaseProvider = FutureProvider<ParseM3UUseCase>((ref) async {
  return ParseM3UUseCase(await ref.watch(liveRepositoryProvider.future));
});

final fetchLiveChannelsUseCaseProvider = FutureProvider<FetchLiveChannelsUseCase>((ref) async {
  return FetchLiveChannelsUseCase(await ref.watch(liveRepositoryProvider.future));
});

// ===== Subscription UseCases =====

final getSubscriptionsUseCaseProvider = FutureProvider<GetSubscriptionsUseCase>((ref) async {
  return GetSubscriptionsUseCase(await ref.watch(subscriptionRepositoryProvider.future));
});

final addSubscriptionUseCaseProvider = FutureProvider<AddSubscriptionUseCase>((ref) async {
  return AddSubscriptionUseCase(await ref.watch(subscriptionRepositoryProvider.future));
});

final deleteSubscriptionUseCaseProvider = FutureProvider<DeleteSubscriptionUseCase>((ref) async {
  return DeleteSubscriptionUseCase(await ref.watch(subscriptionRepositoryProvider.future));
});

final updateSubscriptionUseCaseProvider = FutureProvider<UpdateSubscriptionUseCase>((ref) async {
  return UpdateSubscriptionUseCase(await ref.watch(subscriptionRepositoryProvider.future));
});

final syncSubscriptionUseCaseProvider = FutureProvider<SyncSubscriptionUseCase>((ref) async {
  return SyncSubscriptionUseCase(await ref.watch(subscriptionRepositoryProvider.future));
});

final checkAutoUpdateUseCaseProvider = FutureProvider<CheckAutoUpdateUseCase>((ref) async {
  return CheckAutoUpdateUseCase(await ref.watch(subscriptionRepositoryProvider.future));
});

// ===== History UseCases =====

final getHistoryUseCaseProvider = FutureProvider<GetHistoryUseCase>((ref) async {
  return GetHistoryUseCase(await ref.watch(historyRepositoryProvider.future));
});

final saveRecordUseCaseProvider = FutureProvider<SaveRecordUseCase>((ref) async {
  return SaveRecordUseCase(await ref.watch(historyRepositoryProvider.future));
});

final deleteRecordUseCaseProvider = FutureProvider<DeleteRecordUseCase>((ref) async {
  return DeleteRecordUseCase(await ref.watch(historyRepositoryProvider.future));
});

final clearHistoryUseCaseProvider = FutureProvider<ClearHistoryUseCase>((ref) async {
  return ClearHistoryUseCase(await ref.watch(historyRepositoryProvider.future));
});

// ===== Favorite UseCases =====

final getFavoritesUseCaseProvider = FutureProvider<GetFavoritesUseCase>((ref) async {
  return GetFavoritesUseCase(await ref.watch(favoriteRepositoryProvider.future));
});

final addFavoriteUseCaseProvider = FutureProvider<AddFavoriteUseCase>((ref) async {
  return AddFavoriteUseCase(await ref.watch(favoriteRepositoryProvider.future));
});

final deleteFavoriteUseCaseProvider = FutureProvider<DeleteFavoriteUseCase>((ref) async {
  return DeleteFavoriteUseCase(await ref.watch(favoriteRepositoryProvider.future));
});

final isFavoritedUseCaseProvider = FutureProvider<IsFavoritedUseCase>((ref) async {
  return IsFavoritedUseCase(await ref.watch(favoriteRepositoryProvider.future));
});
