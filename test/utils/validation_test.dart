import 'package:flutter_test/flutter_test.dart';
import 'package:healthy_family_app/utils/validation.dart';

void main() {
  group('validateThaiNationalId', () {
    test('valid ID passes checksum', () {
      // 1101212345123: checksum verified
      final result = validateThaiNationalId('1101212345123');
      expect(result.valid, isTrue);
      expect(result.message, '');
    });

    test('rejects ID with wrong length', () {
      final result = validateThaiNationalId('12345');
      expect(result.valid, isFalse);
      expect(result.message, 'เลขบัตรประชาชนต้องมี 13 หลัก');
    });

    test('rejects ID with non-numeric characters', () {
      final result = validateThaiNationalId('123456789012a');
      expect(result.valid, isFalse);
      expect(result.message, 'เลขบัตรประชาชนต้องเป็นตัวเลขเท่านั้น');
    });

    test('rejects ID with invalid checksum', () {
      final result = validateThaiNationalId('1234567890123');
      expect(result.valid, isFalse);
      expect(result.message, 'เลขบัตรประชาชนไม่ถูกต้อง');
    });

    test('strips dashes and spaces before validating', () {
      final result = validateThaiNationalId('1-1012-12345-12-3');
      expect(result.valid, isTrue);
    });

    test('empty string is invalid', () {
      final result = validateThaiNationalId('');
      expect(result.valid, isFalse);
    });
  });

  group('validateWeight', () {
    test('valid weight passes', () {
      final result = validateWeight(65.0);
      expect(result.valid, isTrue);
      expect(result.message, '');
    });

    test('zero weight fails', () {
      final result = validateWeight(0);
      expect(result.valid, isFalse);
      expect(result.message, 'น้ำหนักต้องมากกว่า 0');
    });

    test('negative weight fails', () {
      final result = validateWeight(-5.0);
      expect(result.valid, isFalse);
      expect(result.message, 'น้ำหนักต้องมากกว่า 0');
    });

    test('weight over 300 fails', () {
      final result = validateWeight(350);
      expect(result.valid, isFalse);
      expect(result.message, 'น้ำหนักไม่ถูกต้อง');
    });

    test('weight at boundary 300 passes', () {
      final result = validateWeight(300);
      expect(result.valid, isTrue);
    });

    test('weight 0.1 passes', () {
      final result = validateWeight(0.1);
      expect(result.valid, isTrue);
    });
  });

  group('validateHeight', () {
    test('valid height passes', () {
      final result = validateHeight(170.0);
      expect(result.valid, isTrue);
      expect(result.message, '');
    });

    test('zero height fails', () {
      final result = validateHeight(0);
      expect(result.valid, isFalse);
      expect(result.message, 'ส่วนสูงต้องมากกว่า 0');
    });

    test('negative height fails', () {
      final result = validateHeight(-10.0);
      expect(result.valid, isFalse);
      expect(result.message, 'ส่วนสูงต้องมากกว่า 0');
    });

    test('height over 250 fails', () {
      final result = validateHeight(260.0);
      expect(result.valid, isFalse);
      expect(result.message, 'ส่วนสูงไม่ถูกต้อง');
    });

    test('height at boundary 250 passes', () {
      final result = validateHeight(250);
      expect(result.valid, isTrue);
    });
  });

  group('formatNationalId', () {
    test('formats 13 digit ID correctly', () {
      expect(formatNationalId('1100700372990'), '1-1007-00372-99-0');
    });

    test('returns original if not 13 digits', () {
      expect(formatNationalId('12345'), '12345');
    });

    test('strips dashes before formatting', () {
      expect(formatNationalId('1-1007-00372-99-0'), '1-1007-00372-99-0');
    });

    test('handles empty string', () {
      expect(formatNationalId(''), '');
    });
  });
}
