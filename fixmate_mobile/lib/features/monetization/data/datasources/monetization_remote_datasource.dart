import '../../../../core/network/dio_client.dart';
import '../models/provider_boost_model.dart';
import '../models/subscription_model.dart';

class MonetizationRemoteDatasource {
  MonetizationRemoteDatasource(this._client);

  final DioClient _client;

  Future<List<ProviderBoostModel>> myBoosts() async {
    final response = await _client.get<Map<String, dynamic>>(
      '/monetization/provider-boost/my',
    );
    final data = response.data?['data'];
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(ProviderBoostModel.fromJson)
          .toList();
    }
    return const [];
  }

  Future<ProviderBoostModel> createBoost({
    required String boostType,
    required int durationDays,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/monetization/provider-boost',
      data: {
        'boostType': boostType,
        'durationDays': durationDays,
        'paymentMethod': 'cash',
      },
    );
    return ProviderBoostModel.fromJson(_unwrap(response.data));
  }

  Future<List<SubscriptionModel>> mySubscriptions() async {
    final response = await _client.get<Map<String, dynamic>>(
      '/monetization/subscription/my',
    );
    final data = response.data?['data'];
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(SubscriptionModel.fromJson)
          .toList();
    }
    return const [];
  }

  Future<SubscriptionModel> createSubscription(String planName) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/monetization/subscription',
      data: {
        'planName': planName,
        'paymentMethod': 'cash',
      },
    );
    return SubscriptionModel.fromJson(_unwrap(response.data));
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic>? response) {
    final data = response?['data'];
    if (data is Map<String, dynamic>) return data;
    return {};
  }
}
