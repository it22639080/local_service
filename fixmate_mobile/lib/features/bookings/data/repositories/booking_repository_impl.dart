import '../../domain/repositories/booking_repository.dart';
import '../datasources/booking_remote_datasource.dart';
import '../models/booking_model.dart';
import '../models/create_booking_request_model.dart';

class BookingRepositoryImpl implements BookingRepository {
  BookingRepositoryImpl(this._datasource);

  final BookingRemoteDatasource _datasource;

  @override
  Future<BookingModel> createBooking(CreateBookingRequestModel request) =>
      _datasource.createBooking(request);

  @override
  Future<BookingListResponse> fetchMyBookings({
    String? status,
    int page = 1,
    int limit = 10,
  }) =>
      _datasource.fetchMyBookings(status: status, page: page, limit: limit);

  @override
  Future<BookingModel> fetchBookingDetails(String id) =>
      _datasource.fetchBookingDetails(id);

  @override
  Future<BookingModel> cancelBooking(String id, {String? reason}) =>
      _datasource.cancelBooking(id, reason: reason);
}
