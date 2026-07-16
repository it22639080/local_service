import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../models/booking_model.dart';
import '../models/create_booking_request_model.dart';

class BookingRemoteDatasource {
  BookingRemoteDatasource(this._client);

  final DioClient _client;

  Future<BookingModel> createBooking(CreateBookingRequestModel request) async {
    final response = await _client.post<Map<String, dynamic>>(
      ApiConstants.bookings,
      data: request.toJson(),
    );
    return BookingModel.fromJson(_unwrap(response.data));
  }

  Future<BookingListResponse> fetchMyBookings({
    String? status,
    int page = 1,
    int limit = 10,
  }) async {
    final response = await _client.get<Map<String, dynamic>>(
      '/bookings/my',
      queryParameters: {
        'page': page,
        'limit': limit,
        if (status != null && status != 'all') 'status': status,
      },
    );
    return BookingListResponse.fromJson(_unwrap(response.data));
  }

  Future<BookingModel> fetchBookingDetails(String id) async {
    final response = await _client.get<Map<String, dynamic>>('/bookings/$id');
    return BookingModel.fromJson(_unwrap(response.data));
  }

  Future<BookingModel> cancelBooking(String id, {String? reason}) async {
    final response = await _client.patch<Map<String, dynamic>>(
      '/bookings/$id/cancel',
      data: {if (reason != null && reason.trim().isNotEmpty) 'reason': reason},
    );
    return BookingModel.fromJson(_unwrap(response.data));
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic>? response) {
    final data = response?['data'];
    if (data is Map<String, dynamic>) return data;
    return {};
  }
}
