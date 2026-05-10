import '../../entities/subscription_entity.dart';
import '../../repositories/subscription_repository.dart';

/// 获取订阅列表用例
class GetSubscriptionsUseCase {
  final SubscriptionRepository _repository;

  GetSubscriptionsUseCase(this._repository);

  Future<List<SubscriptionEntity>> execute() async {
    return _repository.getSubscriptions();
  }
}
