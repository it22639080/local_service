import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/booking_remote_datasource.dart';
import '../../data/models/booking_model.dart';
import '../../data/models/create_booking_request_model.dart';
import '../../data/repositories/booking_repository_impl.dart';
import '../../domain/repositories/booking_repository.dart';

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepositoryImpl(
    BookingRemoteDatasource(ref.watch(dioClientProvider)),
  );
});

final bookingStatusFilterProvider = StateProvider<String>((ref) => 'all');

final myBookingsProvider = FutureProvider<BookingListResponse>((ref) {
  final status = ref.watch(bookingStatusFilterProvider);
  return ref.watch(bookingRepositoryProvider).fetchMyBookings(status: status);
});

final bookingDetailsProvider =
    FutureProvider.family<BookingModel, String>((ref, id) {
  return ref.watch(bookingRepositoryProvider).fetchBookingDetails(id);
});

final bookingActionProvider =
    StateNotifierProvider<BookingActionController, AsyncValue<BookingModel?>>(
  (ref) => BookingActionController(ref.watch(bookingRepositoryProvider)),
);

class BookingActionController extends StateNotifier<AsyncValue<BookingModel?>> {
  BookingActionController(this._repository) : super(const AsyncData(null));

  final BookingRepository _repository;

  Future<BookingModel?> create(CreateBookingRequestModel request) async {
    state = const AsyncLoading();
    try {
      final booking = await _repository.createBooking(request);
      state = AsyncData(booking);
      return booking;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }

  Future<BookingModel?> cancel(String id, {String? reason}) async {
    state = const AsyncLoading();
    try {
      final booking = await _repository.cancelBooking(id, reason: reason);
      state = AsyncData(booking);
      return booking;
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return null;
    }
  }
}
