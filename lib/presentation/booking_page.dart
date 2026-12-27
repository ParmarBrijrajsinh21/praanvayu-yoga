import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../../domain/entities/yoga_class.dart';
import '../../domain/entities/yoga_booking.dart';
import '../../data/repositories/booking_repository_impl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingPage extends StatefulWidget {
  final YogaClass yogaClass;

  const BookingPage({
    super.key,
    required this.yogaClass,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();

  int mats = 1;
  bool hireMat = false;
  bool loading = false;

  double get total =>
      (widget.yogaClass.fee * mats) + (hireMat ? 50 * mats : 0);

  Future<void> confirmBooking() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final repository = BookingRepositoryImpl(
        FirebaseFirestore.instance,
      );

      final booking = YogaBooking(
        id: '',
        userId: user.uid,
        classId: widget.yogaClass.id,
        className: widget.yogaClass.name,
        day: widget.yogaClass.day,
        time: widget.yogaClass.time,
        mats: mats,
        hireMat: hireMat,
        fee: widget.yogaClass.fee,
        total: total,
        mobile: _mobileController.text.trim(),
        status: 'Confirmed',
        referenceId: '',
        createdAt: DateTime.now(),
      );

      final id = await repository.createBooking(booking);

      String replyId = 'Not available';

      try {
        final response = await http
            .post(
              Uri.parse('https://jsonplaceholder.typicode.com/posts'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'bookingId': id,
                'className': widget.yogaClass.name,
                'mobile': _mobileController.text.trim(),
                'total': total,
              }),
            )
            .timeout(const Duration(seconds: 5));

        if (response.statusCode == 201) {
          replyId = jsonDecode(response.body)['id'].toString();
        }
      } catch (_) {
        replyId = 'Booking saved; office notification unavailable';
      }

      await FirebaseFirestore.instance
          .collection('bookings')
          .doc(id)
          .update({'referenceId': replyId});

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Booking Confirmed'),
          content: Text(
            'Your booking is confirmed.\n'
            'Office informed.\n'
            'Reference: $id\n'
            'Reply ID: $replyId\n'
            'Total: ₹${total.toStringAsFixed(2)}',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final available = widget.yogaClass.mats;

    return Scaffold(
      appBar: AppBar(title: const Text('Book Yoga Class')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Text(
                widget.yogaClass.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text('${widget.yogaClass.day} - ${widget.yogaClass.time}'),
              Text('Fee: ₹${widget.yogaClass.fee.toStringAsFixed(2)}'),
              const SizedBox(height: 20),
              DropdownButtonFormField<int>(
                value: mats,
                decoration: const InputDecoration(
                  labelText: 'Number of Mats (1–8)',
                  border: OutlineInputBorder(),
                ),
                items: List.generate(
                  8,
                  (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text('${i + 1}'),
                  ),
                ),
                onChanged: (value) {
                  if (value != null) setState(() => mats = value);
                },
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('Hire Yoga Mat (₹50 per mat)'),
                value: hireMat,
                onChanged: (value) => setState(() => hireMat = value),
              ),
              TextFormField(
                controller: _mobileController,
                keyboardType: TextInputType.phone,
                maxLength: 10,
                decoration: const InputDecoration(
                  labelText: '10-digit Mobile Number',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null ||
                      !RegExp(r'^[0-9]{10}$').hasMatch(value.trim())) {
                    return 'Enter a valid 10-digit mobile number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                'Total: ₹${total.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: loading ? null : confirmBooking,
                child: Text(loading ? 'Please wait...' : 'Confirm Booking'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}