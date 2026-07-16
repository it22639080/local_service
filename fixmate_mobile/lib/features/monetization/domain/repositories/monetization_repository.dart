import '../../data/models/provider_boost_model.dart';
import '../../data/models/subscription_model.dart';

abstract class MonetizationRepository {
  Future<List<ProviderBoostModel>> myBoosts();

  Future<ProviderBoostModel> createBoost({
    required String boostType,
    required int durationDays,
  });

  Future<List<SubscriptionModel>> mySubscriptions();

  Future<SubscriptionModel> createSubscription(String planName);
}
