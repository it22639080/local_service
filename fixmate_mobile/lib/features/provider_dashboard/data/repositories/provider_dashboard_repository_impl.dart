import '../../../bookings/data/models/booking_model.dart';
import '../../../provider_application/data/models/provider_profile_model.dart';
import '../../domain/repositories/provider_dashboard_repository.dart';
import '../datasources/provider_dashboard_remote_datasource.dart';
import '../models/provider_earnings_summary_model.dart';

class ProviderDashboardRepositoryImpl implements ProviderDashboardRepository {
  ProviderDashboardRepositoryImpl(this._datasource);

  final ProviderDashboardRemoteDatasource _datasource;

  @override
  Future<ProviderProfileModel> fetchDashboardProfile() =>
      _datasource.fetchDashboardProfile();

  @override
  Future<BookingListResponse> fetchRequests() => _datasource.fetchRequests();

  @override
  Future<BookingListResponse> fetchJobs() => _datasource.fetchJobs();

  @override
  Future<ProviderEarningsSummaryModel> fetchEarningsSummary() =>
      _datasource.fetchEarningsSummary();

  @override
  Future<BookingModel> fetchBookingDetails(String id) =>
      _datasource.fetchBookingDetails(id);

  @override
  Future<BookingModel> accept(String id) => _datasource.accept(id);

  @override
  Future<BookingModel> reject(String id, {String? reason}) =>
      _datasource.reject(id, reason: reason);

  @override
  Future<BookingModel> start(String id) => _datasource.start(id);

  @override
  Future<BookingModel> complete(String id, {double? finalPrice}) =>
      _datasource.complete(id, finalPrice: finalPrice);
}
