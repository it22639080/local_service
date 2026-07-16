import '../../data/models/booking_model.dart';
import '../../data/models/create_booking_request_model.dart';

abstract class BookingRepository {
  Future<BookingModel> createBooking(CreateBookingRequestModel request);

  Future<BookingListResponse> fetchMyBookings({
    String? status,
    int page,
    int limit,
  });

  Future<BookingModel> fetchBookingDetails(String id);

  Future<BookingModel> cancelBooking(String id, {String? reason});
}
