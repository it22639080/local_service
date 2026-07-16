import '../../domain/repositories/monetization_repository.dart';
import '../datasources/monetization_remote_datasource.dart';
import '../models/provider_boost_model.dart';
import '../models/subscription_model.dart';

class MonetizationRepositoryImpl implements MonetizationRepository {
  MonetizationRepositoryImpl(this._datasource);

  final MonetizationRemoteDatasource _datasource;

  @override
  Future<List<ProviderBoostModel>> myBoosts() => _datasource.myBoosts();

  @override
  Future<ProviderBoostModel> createBoost({
    required String boostType,
    required int durationDays,
  }) =>
      _datasource.createBoost(
        boostType: boostType,
        durationDays: durationDays,
      );

  @override
  Future<List<SubscriptionModel>> mySubscriptions() =>
      _datasource.mySubscriptions();

  @override
  Future<SubscriptionModel> createSubscription(String planName) =>
      _datasource.createSubscription(planName);
}
