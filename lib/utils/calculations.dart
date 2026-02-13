// Health Calculations - BMI, Weight/Height Criteria
// Ported from src/lib/calculations.ts

// คำนวณ BMI
double calculateBMI(double weight, double heightCm) {
  final heightM = heightCm / 100;
  return (weight / (heightM * heightM) * 10).roundToDouble() / 10;
}

// คำนวณอายุจากวันเกิด
int calculateAge(String birthDate) {
  final today = DateTime.now();
  final birth = DateTime.parse(birthDate);
  int age = today.year - birth.year;
  final monthDiff = today.month - birth.month;
  if (monthDiff < 0 || (monthDiff == 0 && today.day < birth.day)) {
    age--;
  }
  return age;
}

// คำนวณอายุเป็นเดือน (สำหรับเด็ก 0-5 ปี)
int calculateAgeInMonths(String birthDate) {
  final today = DateTime.now();
  final birth = DateTime.parse(birthDate);
  return (today.year - birth.year) * 12 + (today.month - birth.month);
}

// กำหนดกลุ่มอายุ
String getAgeGroup(int age) {
  if (age <= 5) return '0-5';
  if (age <= 14) return '6-14';
  if (age <= 18) return '15-18';
  if (age <= 59) return '19-59';
  return '60+';
}

// ชื่อกลุ่มอายุภาษาไทย
String getAgeGroupLabel(String ageGroup) {
  const labels = {
    '0-5': 'อายุ 0-5 ปี',
    '6-14': 'อายุ 6-14 ปี',
    '15-18': 'อายุ 15-18 ปี',
    '19-59': 'อายุ 19-59 ปี',
    '60+': 'อายุ 60 ปีขึ้นไป',
  };
  return labels[ageGroup] ?? ageGroup;
}

// --- Weight/Height criteria tables ---

typedef _Range = ({double min, double max});

const Map<int, _Range> _weightForAgeBoys = {
  0: (min: 2.97, max: 3.63),
  12: (min: 8.64, max: 10.56),
  24: (min: 10.98, max: 13.42),
  36: (min: 12.87, max: 15.73),
  48: (min: 14.67, max: 17.93),
  60: (min: 16.47, max: 20.13),
  72: (min: 18.45, max: 22.55),
  84: (min: 20.61, max: 25.19),
  96: (min: 23.04, max: 28.16),
  108: (min: 25.74, max: 31.46),
  120: (min: 28.80, max: 35.20),
  132: (min: 32.31, max: 39.49),
  144: (min: 36.45, max: 44.55),
  156: (min: 41.04, max: 50.16),
  168: (min: 45.99, max: 56.21),
  180: (min: 50.67, max: 61.93),
  192: (min: 54.72, max: 66.88),
  204: (min: 57.96, max: 70.84),
  216: (min: 60.21, max: 73.59),
};

const Map<int, _Range> _weightForAgeGirls = {
  0: (min: 2.88, max: 3.52),
  12: (min: 8.01, max: 9.79),
  24: (min: 10.35, max: 12.65),
  36: (min: 12.51, max: 15.29),
  48: (min: 14.49, max: 17.71),
  60: (min: 16.38, max: 20.02),
  72: (min: 18.18, max: 22.22),
  84: (min: 20.16, max: 24.64),
  96: (min: 22.50, max: 27.50),
  108: (min: 25.38, max: 31.02),
  120: (min: 28.71, max: 35.09),
  132: (min: 33.21, max: 40.59),
  144: (min: 38.25, max: 46.75),
  156: (min: 41.49, max: 50.71),
  168: (min: 43.83, max: 53.57),
  180: (min: 46.08, max: 56.32),
  192: (min: 47.70, max: 58.30),
  204: (min: 48.96, max: 59.84),
  216: (min: 50.58, max: 61.82),
};

const Map<int, _Range> _heightForAgeBoys = {
  0: (min: 47.41, max: 52.40),
  12: (min: 71.92, max: 79.49),
  24: (min: 82.75, max: 91.46),
  36: (min: 91.30, max: 100.91),
  48: (min: 98.14, max: 108.47),
  60: (min: 104.50, max: 115.50),
  72: (min: 110.20, max: 121.80),
  84: (min: 115.62, max: 127.79),
  96: (min: 120.94, max: 133.67),
  108: (min: 125.97, max: 139.23),
  120: (min: 130.91, max: 144.69),
  132: (min: 135.95, max: 150.26),
  144: (min: 141.65, max: 156.56),
  156: (min: 148.20, max: 163.80),
  168: (min: 155.04, max: 171.36),
  180: (min: 160.55, max: 177.45),
  192: (min: 163.50, max: 180.72),
  204: (min: 165.40, max: 182.81),
  216: (min: 166.63, max: 184.17),
};

const Map<int, _Range> _heightForAgeGirls = {
  0: (min: 46.65, max: 51.56),
  12: (min: 70.30, max: 77.70),
  24: (min: 81.42, max: 89.99),
  36: (min: 90.35, max: 99.86),
  48: (min: 97.57, max: 107.84),
  60: (min: 103.93, max: 114.87),
  72: (min: 109.35, max: 120.86),
  84: (min: 114.76, max: 126.84),
  96: (min: 120.08, max: 132.72),
  108: (min: 125.40, max: 138.60),
  120: (min: 131.67, max: 145.53),
  132: (min: 137.75, max: 152.25),
  144: (min: 143.64, max: 158.76),
  156: (min: 148.01, max: 163.59),
  168: (min: 150.58, max: 166.43),
  180: (min: 151.91, max: 167.90),
  192: (min: 152.38, max: 168.42),
  204: (min: 152.67, max: 168.74),
  216: (min: 154.95, max: 171.26),
};

const Map<int, _Range> _bmiForAgeBoys = {
  0: (min: 12.06, max: 14.74),
  12: (min: 15.12, max: 18.48),
  24: (min: 14.40, max: 17.60),
  36: (min: 13.95, max: 17.05),
  48: (min: 13.77, max: 16.83),
  60: (min: 13.68, max: 16.72),
  72: (min: 13.77, max: 16.83),
  84: (min: 13.95, max: 17.05),
  96: (min: 14.13, max: 17.27),
  108: (min: 14.58, max: 17.82),
  120: (min: 14.94, max: 18.26),
  132: (min: 15.48, max: 18.92),
  144: (min: 16.11, max: 19.69),
  156: (min: 16.92, max: 20.68),
  168: (min: 17.28, max: 21.12),
  180: (min: 17.73, max: 21.67),
  192: (min: 18.45, max: 22.55),
  204: (min: 19.17, max: 23.43),
  216: (min: 19.53, max: 23.87),
};

const Map<int, _Range> _bmiForAgeGirls = {
  0: (min: 11.97, max: 14.63),
  12: (min: 14.67, max: 17.93),
  24: (min: 14.13, max: 17.27),
  36: (min: 13.86, max: 16.94),
  48: (min: 13.77, max: 16.83),
  60: (min: 13.68, max: 16.72),
  72: (min: 13.77, max: 16.83),
  84: (min: 13.86, max: 16.94),
  96: (min: 14.13, max: 17.27),
  108: (min: 14.49, max: 17.71),
  120: (min: 14.94, max: 18.26),
  132: (min: 15.84, max: 19.36),
  144: (min: 16.65, max: 20.35),
  156: (min: 17.01, max: 20.79),
  168: (min: 17.37, max: 21.23),
  180: (min: 17.91, max: 21.89),
  192: (min: 18.45, max: 22.55),
  204: (min: 18.90, max: 23.10),
  216: (min: 18.99, max: 23.21),
};

int _nearestAge(Map<int, _Range> table, int ageMonths) {
  int nearest = table.keys.first;
  int minDiff = (nearest - ageMonths).abs();
  for (final key in table.keys) {
    final diff = (key - ageMonths).abs();
    if (diff < minDiff) {
      minDiff = diff;
      nearest = key;
    }
  }
  return nearest;
}

// คำนวณเกณฑ์น้ำหนักตามอายุ
String getWeightCriteria(double weight, int ageMonths, String gender) {
  final table = gender == 'male' ? _weightForAgeBoys : _weightForAgeGirls;
  final nearest = _nearestAge(table, ageMonths);
  final range = table[nearest];
  if (range == null) return 'normal';
  if (weight < range.min) return 'underweight';
  if (weight > range.max) return 'overweight';
  return 'normal';
}

// คำนวณเกณฑ์ส่วนสูงตามอายุ
String getHeightCriteria(double height, int ageMonths, String gender) {
  final table = gender == 'male' ? _heightForAgeBoys : _heightForAgeGirls;
  final nearest = _nearestAge(table, ageMonths);
  final range = table[nearest];
  if (range == null) return 'normal';
  if (height < range.min) return 'short';
  if (height > range.max) return 'tall';
  return 'normal';
}

// คำนวณเกณฑ์น้ำหนักตามส่วนสูง (ใช้ BMI ตามอายุ)
String getWeightForHeightCriteria(
  double weight,
  double height,
  String gender, [
  int? ageMonths,
]) {
  final bmi = calculateBMI(weight, height);

  if (ageMonths == null) {
    if (bmi < 14) return 'underweight';
    if (bmi > 22) return 'overweight';
    return 'normal';
  }

  final table = gender == 'male' ? _bmiForAgeBoys : _bmiForAgeGirls;
  final nearest = _nearestAge(table, ageMonths);
  final range = table[nearest];
  if (range == null) return 'normal';
  if (bmi < range.min) return 'underweight';
  if (bmi > range.max) return 'overweight';
  return 'normal';
}

// ตรวจสอบผ่านเกณฑ์สุขภาพตามกลุ่มอายุ
bool checkPassedCriteria(String ageGroup, Map<String, dynamic> data) {
  switch (ageGroup) {
    case '0-5':
      return data['weight_criteria'] == 'normal' &&
          data['height_criteria'] == 'normal' &&
          data['vaccination'] == 'complete' &&
          data['development'] == 'normal';
    case '6-14':
      return data['weight_criteria'] == 'normal' &&
          data['height_criteria'] == 'normal' &&
          data['vaccination'] == 'complete' &&
          data['development'] == 'normal' &&
          (data['oral_health'] == 'normal' ||
              data['oral_health'] == 'abnormal_treated');
    case '15-18':
      return data['alcohol'] == 'never' &&
          data['smoking'] == 'never' &&
          data['drug_use'] == 'never';
    case '19-59':
    case '60+':
      final bmi = (data['bmi'] as num?)?.toDouble() ?? 0;
      final bmiPassed = bmi >= 18.5 && bmi <= 24.9;
      return bmiPassed &&
          (data['diabetes'] == 'no' || data['diabetes'] == 'hba1c_low') &&
          (data['hypertension'] == 'no' ||
              data['hypertension'] == 'bp_controlled') &&
          data['dependency'] != 'no_caregiver';
    default:
      return false;
  }
}

// แปลงค่าเกณฑ์เป็นภาษาไทย
class CriteriaLabels {
  static const Map<String, String> weightCriteria = {
    'normal': 'ปกติ',
    'underweight': 'น้ำหนักต่ำกว่าเกณฑ์',
    'overweight': 'น้ำหนักเกินเกณฑ์',
  };

  static const Map<String, String> heightCriteria = {
    'normal': 'ปกติ',
    'short': 'เตี้ยกว่าเกณฑ์',
    'tall': 'สูงกว่าเกณฑ์',
  };

  static const Map<String, String> weightForHeight = {
    'normal': 'สมส่วน',
    'underweight': 'ผอม',
    'overweight': 'อ้วน',
  };

  static const Map<String, String> vaccination = {
    'complete': 'ครบตามช่วงอายุ',
    'incomplete': 'ไม่ครบตามช่วงอายุ',
  };

  static const Map<String, String> development = {
    'normal': 'สมวัย',
    'delayed_referred': 'ไม่สมวัย (ได้รับการส่งต่อ)',
    'delayed': 'ไม่สมวัย',
  };

  static const Map<String, String> ironSupplement = {
    'received': 'ได้รับ',
    'not_received': 'ไม่ได้รับ',
  };

  static const Map<String, String> oralHealth = {
    'normal': 'ตรวจแล้วไม่พบความผิดปกติ',
    'abnormal_treated': 'พบความผิดปกติ (ได้รับบริการส่งต่อ/แก้ไข)',
    'abnormal_untreated': 'พบความผิดปกติ (ยังไม่ได้รับบริการ)',
    'not_checked': 'ไม่ได้รับการตรวจ',
  };

  static const Map<String, String> alcohol = {
    'regular': 'ดื่มเป็นประจำ',
    'occasional': 'ดื่มเป็นครั้งคราว',
    'never': 'ไม่ดื่ม',
  };

  static const Map<String, String> smoking = {
    'regular': 'สูบเป็นประจำ',
    'occasional': 'สูบเป็นครั้งคราว',
    'never': 'ไม่สูบ',
  };

  static const Map<String, String> drugUse = {
    'used': 'เคยใช้',
    'using': 'ใช้อยู่',
    'never': 'ไม่ใช้',
  };

  static const Map<String, String> diabetes = {
    'no': 'ไม่ป่วย',
    'hba1c_low': 'ป่วย HbA1C น้อยกว่า 8.5',
    'hba1c_high': 'ป่วย HbA1C มากกว่า 8.6',
    'other': 'อื่นๆ',
  };

  static const Map<String, String> hypertension = {
    'no': 'ไม่ป่วย',
    'bp_controlled': 'ป่วย ความดันน้อยกว่า 140/90 mmHg',
    'bp_uncontrolled': 'ป่วย ความดันมากกว่า 140/90 mmHg',
  };

  static const Map<String, String> dependency = {
    'independent': 'ดูแลตนเองได้',
    'has_caregiver': 'มีคนดูแล ได้แก่ ครอบครัว/ทีมดูแลผู้มีภาวะพึ่งพิง',
    'no_caregiver': 'ไม่ได้รับการดูแล',
  };
}
