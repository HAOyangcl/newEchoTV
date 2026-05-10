import '../../entities/subscription_entity.dart';
import '../../repositories/subscription_repository.dart';

/// 添加订阅用例
class AddSubscriptionUseCase {
  final SubscriptionRepository _repository;

  AddSubscriptionUseCase(this._repository);

  Future<void> execute(SubscriptionEntity subscription) async {
    if (subscription.name.trim().isEmpty) {
      throw ArgumentError('Subscription name cannot be empty');
    }
    if (subscription.url.trim().isEmpty) {
      throw ArgumentError('Subscription URL cannot be empty');
    }

    return _repository.addSubscription(subscription);
  }
}
