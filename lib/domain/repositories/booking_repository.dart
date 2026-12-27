import '../entities/yoga_booking.dart';

abstract class BookingRepository {
  Future<String> createBooking(YogaBooking booking);
  Stream<List<YogaBooking>> watchBookings(String userId);
  Future<void> cancelBooking(String bookingId);
}
