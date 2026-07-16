import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../bookings/data/models/booking_model.dart';
import '../../domain/repositories/provider_dashboard_repository.dart';
import 'provider_dashboard_provider.dart';

final providerJobFilterProvider = StateProvider<String>((ref) => 'all');

final providerRequestsProvider = FutureProvider<BookingListResponse>((ref) {
  return ref.watch(providerDashboardRepositoryProvider).fetchRequests();
});

final providerJobsProvider = FutureProvider<BookingListResponse>((ref) async {
  final filter = ref.watch(providerJobFilterProvider);
  final response =
      await ref.watch(providerDashboardRepositoryProvider).fetchJobs();
  if (filter == 'all') return response;
  return BookingListResponse(
    items: response.items.where((booking) => booking.status == filter).toList(),
    page: response.page,
    limit: response.limit,
    total: response.total,
    totalPages: response.totalPages,
  );
});

final providerJobDetailsProvider =
    FutureProvider.family<BookingModel, String>((ref, id) {
  return ref.watch(providerDashboardRepositoryProvider).fetchBookingDetails(id);
});

final providerBookingActionProvider = StateNotifierProvider<
    ProviderBookingActionController, AsyncValue<BookingModel?>>(
  (ref) => ProviderBookingActionController(
    ref.watch(providerDashboardRepositoryProvider),
  ),
);

class ProviderBookingActionController
    extends StateNotifier<AsyncValue<BookingModel?>> {
  ProviderBookingActionController(this._repository)
      : super(const AsyncData(null));

  final ProviderDashboardRepository _repository;

  Future<BookingModel?> accept(String id) => _run(() => _repository.accept(id));

  Future<BookingModel?> reject(String id, {String? reason}) =>
      _run(() => _repository.reject(id, reason: reason));

  Future<BookingModel?> start(String id) => _run(() => _repository.start(id));

  Future<BookingModel?> complete(String id, {double? finalPrice}) =>
      _run(() => _repository.complete(id, finalPrice: finalPrice));

  Future<BookingModel?> _run(Future<BookingModel> Function() action) async {
    state = const AsyncLoading();
    try {
      final booking = await action();
      state = AsyncData(booking);
      return booking;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }
}
