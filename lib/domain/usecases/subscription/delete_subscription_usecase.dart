import '../../repositories/subscription_repository.dart';

/// 删除订阅用例
class DeleteSubscriptionUseCase {
  final SubscriptionRepository _repository;

  DeleteSubscriptionUseCase(this._repository);

  Future<void> execute(String id) async {
    if (id.trim().isEmpty) {
      throw ArgumentError('Subscription ID cannot be empty');
    }

    return _repository.deleteSubscription(id);
  }
}
