import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Praanvayu Yoga Studio Tests', () {
    test('App basic calculation test', () {
      expect(2 + 2, 4);
    });

    test('Yoga class fee calculation', () {
      const double fee = 500;
      const int mats = 2;

      final total = fee * mats;

      expect(total, 1000);
    });

    test('Yoga class mat limit test', () {
      const int selectedMats = 8;

      expect(selectedMats <= 8, true);
    });

    test('Mobile number length test', () {
      const String mobile = '9876543210';

      expect(mobile.length, 10);
    });

    test('Password minimum length test', () {
      const String password = 'yoga123';

      expect(password.length >= 6, true);
    });
  });
}
