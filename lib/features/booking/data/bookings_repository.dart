import '../../../core/network/api_client.dart';
import '../../tracking/data/models/tracking_model.dart';
import 'models/booking_model.dart';

class BookingsRepository {
  final ApiClient _api = ApiClient.instance;

  Future<List<BookingModel>> getBookings() async {
    final data = await _api.get('/bookings') as List;
    return data
        .map((e) => BookingModel.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  /// [date] is "YYYY-MM-DD" and [time] is "HH:mm".
  Future<BookingModel> createBooking({
    required String driverId,
    required String childId,
    required String pickupAddress,
    required String destination,
    required String date,
    required String time,
    required String notes,
  }) async {
    final data = await _api.post(
      '/bookings',
      data: {
        'driverId': driverId,
        'childId': childId,
        'pickupAddress': pickupAddress.trim(),
        'destination': destination.trim(),
        'date': date,
        'time': time,
        'notes': notes.trim(),
      },
    );
    return BookingModel.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<BookingModel> cancelBooking(String id) async {
    final data = await _api.patch('/bookings/$id/cancel');
    return BookingModel.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<TrackingModel> getTracking(String bookingId) async {
    final data = await _api.get('/bookings/$bookingId/tracking');
    return TrackingModel.fromJson((data as Map).cast<String, dynamic>());
  }
}
