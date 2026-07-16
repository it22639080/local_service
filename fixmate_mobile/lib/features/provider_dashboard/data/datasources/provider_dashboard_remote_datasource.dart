import '../../../../core/network/dio_client.dart';
import '../../../bookings/data/models/booking_model.dart';
import '../../../provider_application/data/models/provider_profile_model.dart';
import '../models/provider_earnings_summary_model.dart';

class ProviderDashboardRemoteDatasource {
  ProviderDashboardRemoteDatasource(this._client);

  final DioClient _client;

  Future<ProviderProfileModel> fetchDashboardProfile() async {
    final response = await _client.get<Map<String, dynamic>>(
      '/providers/dashboard',
    );
    final data = response.data?['data'];
    if (data is Map<String, dynamic> &&
        data['profile'] is Map<String, dynamic>) {
      return ProviderProfileModel.fromJson(
          data['profile'] as Map<String, dynamic>);
    }
    return ProviderProfileModel.fromJson({});
  }

  Future<BookingListResponse> fetchRequests() async {
    final response = await _client.get<Map<String, dynamic>>(
      '/bookings/provider/requests',
    );
    return BookingListResponse.fromJson(_unwrap(response.data));
  }

  Future<BookingListResponse> fetchJobs() async {
    final response = await _client.get<Map<String, dynamic>>(
      '/bookings/provider/jobs',
    );
    return BookingListResponse.fromJson(_unwrap(response.data));
  }

  Future<ProviderEarningsSummaryModel> fetchEarningsSummary() async {
    final response = await _client.get<Map<String, dynamic>>(
      '/providers/earnings/summary',
    );
    return ProviderEarningsSummaryModel.fromJson(_unwrap(response.data));
  }

  Future<BookingModel> fetchBookingDetails(String id) async {
    final response = await _client.get<Map<String, dynamic>>('/bookings/$id');
    return BookingModel.fromJson(_unwrap(response.data));
  }

  Future<BookingModel> accept(String id) =>
      _patchAction('/bookings/$id/accept');

  Future<BookingModel> reject(String id, {String? reason}) => _patchAction(
        '/bookings/$id/reject',
        data: {
          if (reason != null && reason.trim().isNotEmpty) 'reason': reason
        },
      );

  Future<BookingModel> start(String id) => _patchAction('/bookings/$id/start');

  Future<BookingModel> complete(String id, {double? finalPrice}) =>
      _patchAction(
        '/bookings/$id/complete',
        data: {if (finalPrice != null) 'finalPrice': finalPrice},
      );

  Future<BookingModel> _patchAction(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    final response = await _client.patch<Map<String, dynamic>>(
      path,
      data: data ?? {},
    );
    return BookingModel.fromJson(_unwrap(response.data));
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic>? response) {
    final data = response?['data'];
    if (data is Map<String, dynamic>) return data;
    return {};
  }
}
