// Thai date formatting utilities
// Ported from src/lib/validation.ts formatThaiDate

const _thaiMonths = [
  'มกราคม', 'กุมภาพันธ์', 'มีนาคม', 'เมษายน', 'พฤษภาคม', 'มิถุนายน',
  'กรกฎาคม', 'สิงหาคม', 'กันยายน', 'ตุลาคม', 'พฤศจิกายน', 'ธันวาคม',
];

// แปลงวันที่เป็นรูปแบบไทย เช่น "1 มกราคม 2567"
String formatThaiDate(String dateStr) {
  try {
    final date = DateTime.parse(dateStr);
    final day = date.day;
    final month = _thaiMonths[date.month - 1];
    final year = date.year + 543; // แปลงเป็น พ.ศ.
    return '$day $month $year';
  } catch (_) {
    return dateStr;
  }
}

// แปลงวันที่เป็นรูปแบบสั้น เช่น "1 ม.ค. 67"
String formatThaiDateShort(String dateStr) {
  const shortMonths = [
    'ม.ค.', 'ก.พ.', 'มี.ค.', 'เม.ย.', 'พ.ค.', 'มิ.ย.',
    'ก.ค.', 'ส.ค.', 'ก.ย.', 'ต.ค.', 'พ.ย.', 'ธ.ค.',
  ];
  try {
    final date = DateTime.parse(dateStr);
    final day = date.day;
    final month = shortMonths[date.month - 1];
    final year = (date.year + 543) % 100;
    return '$day $month $year';
  } catch (_) {
    return dateStr;
  }
}
