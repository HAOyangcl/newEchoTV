import 'package:dio/dio.dart';
import '../../domain/entities/subscription_entity.dart';
import '../../domain/repositories/subscription_repository.dart';

/// 订阅管理仓库实现
class SubscriptionRepositoryImpl implements SubscriptionRepository {
  final Dio _dio;

  SubscriptionRepositoryImpl({
    Dio? dio,
  }) : _dio = dio ?? Dio();

  @override
  Future<List<SubscriptionEntity>> getSubscriptions() async {
    // 从本地存储读取订阅列表
    // 简化实现，返回空列表
    return [];
  }

  @override
  Future<void> saveSubscriptions(List<SubscriptionEntity> subscriptions) async {
    // 保存订阅列表到本地存储
    // 简化实现
  }

  @override
  Future<void> addSubscription(SubscriptionEntity subscription) async {
    final subscriptions = await getSubscriptions();
    subscriptions.add(subscription);
    await saveSubscriptions(subscriptions);
  }

  @override
  Future<void> deleteSubscription(String id) async {
    final subscriptions = await getSubscriptions();
    subscriptions.removeWhere((sub) => sub.id == id);
    await saveSubscriptions(subscriptions);
  }

  @override
  Future<void> updateSubscription(SubscriptionEntity subscription) async {
    final subscriptions = await getSubscriptions();
    final index = subscriptions.indexWhere((sub) => sub.id == subscription.id);
    if (index != -1) {
      subscriptions[index] = subscription;
      await saveSubscriptions(subscriptions);
    }
  }

  @override
  Future<void> syncFromUrl(String url, {String? subscriptionId}) async {
    try {
      final response = await _dio.get(url);
      final json = response.data as Map<String, dynamic>;
      await importFromJson(json, subscriptionId: subscriptionId);

      // 更新最后更新时间
      if (subscriptionId != null) {
        final subscriptions = await getSubscriptions();
        final index = subscriptions.indexWhere((sub) => sub.id == subscriptionId);
        if (index != -1) {
          final updated = subscriptions[index].copyWith(lastUpdate: DateTime.now());
          await updateSubscription(updated);
        }
      }
    } catch (e) {
      throw Exception('Failed to sync from URL: $e');
    }
  }

  @override
  Future<void> importFromJson(Map<String, dynamic> json, {String? subscriptionId}) async {
    // 解析 JSON 配置并导入
    // 简化实现，具体逻辑取决于配置格式
  }

  @override
  Future<void> checkAndRefreshAutoUpdateSubscriptions() async {
    final subscriptions = await getSubscriptions();
    final autoUpdateSubs = subscriptions.where((sub) => sub.autoUpdate).toList();

    for (final sub in autoUpdateSubs) {
      // 检查是否需要更新（例如超过24小时）
      final shouldRefresh = sub.lastUpdate == null ||
          DateTime.now().difference(sub.lastUpdate!).inHours >= 24;

      if (shouldRefresh) {
        try {
          await syncFromUrl(sub.url, subscriptionId: sub.id);
        } catch (e) {
          // 记录错误但继续处理其他订阅
        }
      }
    }
  }
}
