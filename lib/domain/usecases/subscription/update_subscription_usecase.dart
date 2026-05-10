import '../../entities/subscription_entity.dart';
import '../../repositories/subscription_repository.dart';

/// 更新订阅用例
class UpdateSubscriptionUseCase {
  final SubscriptionRepository _repository;

  UpdateSubscriptionUseCase(this._repository);

  Future<void> execute(SubscriptionEntity subscription) async {
    return _repository.updateSubscription(subscription);
  }
}
