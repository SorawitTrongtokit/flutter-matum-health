// Validation functions for Thai National ID and dates
// Ported from src/lib/validation.ts

// ตรวจสอบเลขบัตรประชาชน 13 หลัก
({bool valid, String message}) validateThaiNationalId(String id) {
  final cleanId = id.replaceAll(RegExp(r'[\s-]'), '');

  if (cleanId.length != 13) {
    return (valid: false, message: 'เลขบัตรประชาชนต้องมี 13 หลัก');
  }

  if (!RegExp(r'^\d{13}$').hasMatch(cleanId)) {
    return (valid: false, message: 'เลขบัตรประชาชนต้องเป็นตัวเลขเท่านั้น');
  }

  // Checksum validation
  int sum = 0;
  for (int i = 0; i < 12; i++) {
    sum += int.parse(cleanId[i]) * (13 - i);
  }
  final checkDigit = (11 - (sum % 11)) % 10;
  if (checkDigit != int.parse(cleanId[12])) {
    return (valid: false, message: 'เลขบัตรประชาชนไม่ถูกต้อง');
  }

  return (valid: true, message: '');
}

// ตรวจสอบน้ำหนัก
({bool valid, String message}) validateWeight(double weight) {
  if (weight <= 0) {
    return (valid: false, message: 'น้ำหนักต้องมากกว่า 0');
  }
  if (weight > 300) {
    return (valid: false, message: 'น้ำหนักไม่ถูกต้อง');
  }
  return (valid: true, message: '');
}

// ตรวจสอบส่วนสูง
({bool valid, String message}) validateHeight(double height) {
  if (height <= 0) {
    return (valid: false, message: 'ส่วนสูงต้องมากกว่า 0');
  }
  if (height > 250) {
    return (valid: false, message: 'ส่วนสูงไม่ถูกต้อง');
  }
  return (valid: true, message: '');
}

// Format เลขบัตรประชาชนให้อ่านง่าย
String formatNationalId(String id) {
  final clean = id.replaceAll(RegExp(r'[\s-]'), '');
  if (clean.length != 13) return id;
  return '${clean[0]}-${clean.substring(1, 5)}-${clean.substring(5, 10)}-${clean.substring(10, 12)}-${clean[12]}';
}
