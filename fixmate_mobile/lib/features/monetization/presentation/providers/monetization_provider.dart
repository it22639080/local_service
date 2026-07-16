import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/monetization_remote_datasource.dart';
import '../../data/models/provider_boost_model.dart';
import '../../data/models/subscription_model.dart';
import '../../data/repositories/monetization_repository_impl.dart';
import '../../domain/repositories/monetization_repository.dart';

final monetizationRepositoryProvider = Provider<MonetizationRepository>((ref) {
  return MonetizationRepositoryImpl(
    MonetizationRemoteDatasource(ref.watch(dioClientProvider)),
  );
});

final myBoostsProvider = FutureProvider<List<ProviderBoostModel>>((ref) {
  return ref.watch(monetizationRepositoryProvider).myBoosts();
});

final mySubscriptionsProvider = FutureProvider<List<SubscriptionModel>>((ref) {
  return ref.watch(monetizationRepositoryProvider).mySubscriptions();
});

final monetizationActionProvider =
    StateNotifierProvider<MonetizationActionController, AsyncValue<Object?>>(
  (ref) => MonetizationActionController(
    ref.watch(monetizationRepositoryProvider),
  ),
);

class MonetizationActionController extends StateNotifier<AsyncValue<Object?>> {
  MonetizationActionController(this._repository) : super(const AsyncData(null));

  final MonetizationRepository _repository;

  Future<bool> activateBoost(String boostType, int durationDays) async {
    state = const AsyncLoading();
    try {
      final boost = await _repository.createBoost(
        boostType: boostType,
        durationDays: durationDays,
      );
      state = AsyncData(boost);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  Future<bool> activateSubscription(String planName) async {
    state = const AsyncLoading();
    try {
      final subscription = await _repository.createSubscription(planName);
      state = AsyncData(subscription);
      return true;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }
}
