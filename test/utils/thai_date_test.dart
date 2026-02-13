import 'package:flutter_test/flutter_test.dart';
import 'package:healthy_family_app/utils/thai_date.dart';

void main() {
  group('formatThaiDate', () {
    test('formats date with Buddhist Era year', () {
      expect(formatThaiDate('2024-01-15'), '15 มกราคม 2567');
    });

    test('formats date in June', () {
      expect(formatThaiDate('2023-06-01'), '1 มิถุนายน 2566');
    });

    test('formats date in December', () {
      expect(formatThaiDate('2000-12-25'), '25 ธันวาคม 2543');
    });

    test('formats February date', () {
      expect(formatThaiDate('2024-02-29'), '29 กุมภาพันธ์ 2567');
    });

    test('returns original string for invalid date', () {
      expect(formatThaiDate('not-a-date'), 'not-a-date');
    });

    test('returns original string for empty string', () {
      expect(formatThaiDate(''), '');
    });
  });

  group('formatThaiDateShort', () {
    test('formats date with short month and 2-digit BE year', () {
      expect(formatThaiDateShort('2024-01-15'), '15 ม.ค. 67');
    });

    test('formats June date short', () {
      expect(formatThaiDateShort('2023-06-01'), '1 มิ.ย. 66');
    });

    test('formats December date short', () {
      expect(formatThaiDateShort('2000-12-25'), '25 ธ.ค. 43');
    });

    test('formats March date short', () {
      expect(formatThaiDateShort('2024-03-10'), '10 มี.ค. 67');
    });

    test('returns original string for invalid date', () {
      expect(formatThaiDateShort('invalid'), 'invalid');
    });
  });
}
