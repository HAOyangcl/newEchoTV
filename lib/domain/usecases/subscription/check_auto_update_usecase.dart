import '../../repositories/subscription_repository.dart';

/// 检查自动更新订阅用例
class CheckAutoUpdateUseCase {
  final SubscriptionRepository _repository;

  CheckAutoUpdateUseCase(this._repository);

  Future<void> execute() async {
    return _repository.checkAndRefreshAutoUpdateSubscriptions();
  }
}
