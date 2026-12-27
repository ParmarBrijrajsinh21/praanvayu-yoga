import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/yoga_booking.dart';
import '../../domain/repositories/booking_repository.dart';

class BookingRepositoryImpl implements BookingRepository {
  final FirebaseFirestore firestore;

  BookingRepositoryImpl(this.firestore);

  @override
  Future<String> createBooking(YogaBooking booking) async {
    final doc = firestore.collection('bookings').doc();

    await doc.set(booking.toMap());

    return doc.id;
  }

  @override
  Stream<List<YogaBooking>> watchBookings(String userId) {
    return firestore
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
          final bookings = snapshot.docs
              .map((doc) => YogaBooking.fromMap(doc.data(), doc.id))
              .toList();

          bookings.sort((a, b) => b.createdAt.compareTo(a.createdAt));

          return bookings;
        });
  }

  @override
  Future<void> cancelBooking(String bookingId) async {
    await firestore.collection('bookings').doc(bookingId).update({
      'status': 'Cancelled',
    });
  }
}
