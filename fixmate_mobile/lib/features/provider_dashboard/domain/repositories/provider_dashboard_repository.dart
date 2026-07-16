import '../../../bookings/data/models/booking_model.dart';
import '../../../provider_application/data/models/provider_profile_model.dart';
import '../../data/models/provider_earnings_summary_model.dart';

abstract class ProviderDashboardRepository {
  Future<ProviderProfileModel> fetchDashboardProfile();

  Future<BookingListResponse> fetchRequests();

  Future<BookingListResponse> fetchJobs();

  Future<ProviderEarningsSummaryModel> fetchEarningsSummary();

  Future<BookingModel> fetchBookingDetails(String id);

  Future<BookingModel> accept(String id);

  Future<BookingModel> reject(String id, {String? reason});

  Future<BookingModel> start(String id);

  Future<BookingModel> complete(String id, {double? finalPrice});
}
