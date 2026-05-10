import '../entities/subscription_entity.dart';

/// 订阅管理仓库接口
abstract class SubscriptionRepository {
  /// 获取所有订阅
  Future<List<SubscriptionEntity>> getSubscriptions();

  /// 保存订阅列表
  Future<void> saveSubscriptions(List<SubscriptionEntity> subscriptions);

  /// 添加订阅
  Future<void> addSubscription(SubscriptionEntity subscription);

  /// 删除订阅
  Future<void> deleteSubscription(String id);

  /// 更新订阅
  Future<void> updateSubscription(SubscriptionEntity subscription);

  /// 从 URL 同步配置
  Future<void> syncFromUrl(String url, {String? subscriptionId});

  /// 导入 JSON 配置
  Future<void> importFromJson(Map<String, dynamic> json, {String? subscriptionId});

  /// 检查并自动更新订阅
  Future<void> checkAndRefreshAutoUpdateSubscriptions();
}
