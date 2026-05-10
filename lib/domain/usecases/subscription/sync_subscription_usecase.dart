import '../../repositories/subscription_repository.dart';

/// 同步订阅用例
class SyncSubscriptionUseCase {
  final SubscriptionRepository _repository;

  SyncSubscriptionUseCase(this._repository);

  Future<void> execute(String url, {String? subscriptionId}) async {
    if (url.trim().isEmpty) {
      throw ArgumentError('URL cannot be empty');
    }

    return _repository.syncFromUrl(url, subscriptionId: subscriptionId);
  }
}
