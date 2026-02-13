import 'package:flutter_test/flutter_test.dart';
import 'package:healthy_family_app/utils/calculations.dart';

void main() {
  group('calculateBMI', () {
    test('calculates BMI correctly for normal adult', () {
      // 70 kg, 170 cm => BMI ~24.2
      final bmi = calculateBMI(70, 170);
      expect(bmi, closeTo(24.2, 0.1));
    });

    test('calculates BMI correctly for underweight', () {
      // 45 kg, 170 cm => BMI ~15.6
      final bmi = calculateBMI(45, 170);
      expect(bmi, closeTo(15.6, 0.1));
    });

    test('calculates BMI correctly for overweight', () {
      // 100 kg, 170 cm => BMI ~34.6
      final bmi = calculateBMI(100, 170);
      expect(bmi, closeTo(34.6, 0.1));
    });

    test('calculates BMI for child', () {
      // 15 kg, 100 cm => BMI 15.0
      final bmi = calculateBMI(15, 100);
      expect(bmi, closeTo(15.0, 0.1));
    });
  });

  group('calculateAge', () {
    test('calculates age correctly for past birthday this year', () {
      final now = DateTime.now();
      final birthDate = DateTime(now.year - 30, 1, 1).toIso8601String().split('T')[0];
      final age = calculateAge(birthDate);
      // If today is after Jan 1, age should be 30
      if (now.month > 1 || (now.month == 1 && now.day >= 1)) {
        expect(age, 30);
      }
    });

    test('calculates age for future birthday this year', () {
      final now = DateTime.now();
      final birthDate = DateTime(now.year - 25, 12, 31).toIso8601String().split('T')[0];
      final age = calculateAge(birthDate);
      // If today is before Dec 31, age should be 24
      if (now.month < 12 || (now.month == 12 && now.day < 31)) {
        expect(age, 24);
      } else {
        expect(age, 25);
      }
    });

    test('calculates age 0 for newborn', () {
      final now = DateTime.now();
      final birthDate = DateTime(now.year, now.month, now.day).toIso8601String().split('T')[0];
      expect(calculateAge(birthDate), 0);
    });
  });

  group('calculateAgeInMonths', () {
    test('calculates months correctly', () {
      final now = DateTime.now();
      final birthDate = DateTime(now.year - 2, now.month, 1).toIso8601String().split('T')[0];
      final months = calculateAgeInMonths(birthDate);
      expect(months, 24);
    });

    test('returns 0 for today', () {
      final now = DateTime.now();
      final birthDate = DateTime(now.year, now.month, now.day).toIso8601String().split('T')[0];
      expect(calculateAgeInMonths(birthDate), 0);
    });
  });

  group('getAgeGroup', () {
    test('returns 0-5 for age 0', () => expect(getAgeGroup(0), '0-5'));
    test('returns 0-5 for age 3', () => expect(getAgeGroup(3), '0-5'));
    test('returns 0-5 for age 5', () => expect(getAgeGroup(5), '0-5'));
    test('returns 6-14 for age 6', () => expect(getAgeGroup(6), '6-14'));
    test('returns 6-14 for age 10', () => expect(getAgeGroup(10), '6-14'));
    test('returns 6-14 for age 14', () => expect(getAgeGroup(14), '6-14'));
    test('returns 15-18 for age 15', () => expect(getAgeGroup(15), '15-18'));
    test('returns 15-18 for age 18', () => expect(getAgeGroup(18), '15-18'));
    test('returns 19-59 for age 19', () => expect(getAgeGroup(19), '19-59'));
    test('returns 19-59 for age 40', () => expect(getAgeGroup(40), '19-59'));
    test('returns 19-59 for age 59', () => expect(getAgeGroup(59), '19-59'));
    test('returns 60+ for age 60', () => expect(getAgeGroup(60), '60+'));
    test('returns 60+ for age 80', () => expect(getAgeGroup(80), '60+'));
  });

  group('getAgeGroupLabel', () {
    test('returns Thai label for 0-5', () {
      expect(getAgeGroupLabel('0-5'), 'อายุ 0-5 ปี');
    });
    test('returns Thai label for 6-14', () {
      expect(getAgeGroupLabel('6-14'), 'อายุ 6-14 ปี');
    });
    test('returns Thai label for 15-18', () {
      expect(getAgeGroupLabel('15-18'), 'อายุ 15-18 ปี');
    });
    test('returns Thai label for 19-59', () {
      expect(getAgeGroupLabel('19-59'), 'อายุ 19-59 ปี');
    });
    test('returns Thai label for 60+', () {
      expect(getAgeGroupLabel('60+'), 'อายุ 60 ปีขึ้นไป');
    });
    test('returns raw value for unknown group', () {
      expect(getAgeGroupLabel('unknown'), 'unknown');
    });
  });

  group('getWeightCriteria', () {
    test('returns normal for weight within range (boy 12m)', () {
      expect(getWeightCriteria(9.5, 12, 'male'), 'normal');
    });

    test('returns underweight for low weight (boy 12m)', () {
      expect(getWeightCriteria(7.0, 12, 'male'), 'underweight');
    });

    test('returns overweight for high weight (boy 12m)', () {
      expect(getWeightCriteria(12.0, 12, 'male'), 'overweight');
    });

    test('returns normal for weight within range (girl 24m)', () {
      expect(getWeightCriteria(11.5, 24, 'female'), 'normal');
    });

    test('returns underweight for low weight (girl 24m)', () {
      expect(getWeightCriteria(8.0, 24, 'female'), 'underweight');
    });

    test('uses nearest age when exact age not in table', () {
      // 18 months => nearest is 12
      expect(getWeightCriteria(9.5, 18, 'male'), 'normal');
    });
  });

  group('getHeightCriteria', () {
    test('returns normal for height within range (boy 12m)', () {
      expect(getHeightCriteria(75.0, 12, 'male'), 'normal');
    });

    test('returns short for low height (boy 12m)', () {
      expect(getHeightCriteria(65.0, 12, 'male'), 'short');
    });

    test('returns tall for high height (boy 12m)', () {
      expect(getHeightCriteria(85.0, 12, 'male'), 'tall');
    });

    test('returns normal for height within range (girl 60m)', () {
      expect(getHeightCriteria(110.0, 60, 'female'), 'normal');
    });
  });

  group('getWeightForHeightCriteria', () {
    test('returns normal when BMI is within range with age', () {
      // boy 60m, weight 18 kg, height 110 cm => BMI ~14.9, range 13.68-16.72
      expect(getWeightForHeightCriteria(18, 110, 'male', 60), 'normal');
    });

    test('returns underweight when BMI is below range', () {
      // boy 60m, weight 12 kg, height 110 cm => BMI ~9.9
      expect(getWeightForHeightCriteria(12, 110, 'male', 60), 'underweight');
    });

    test('returns overweight when BMI is above range', () {
      // boy 60m, weight 25 kg, height 110 cm => BMI ~20.7
      expect(getWeightForHeightCriteria(25, 110, 'male', 60), 'overweight');
    });

    test('uses fallback ranges when ageMonths is null', () {
      // 70 kg, 170 cm => BMI ~24.2 => should still be in range (14-22 => overweight)
      expect(getWeightForHeightCriteria(70, 170, 'male'), 'overweight');
      // 60 kg, 170 cm => BMI ~20.8 => normal (14-22)
      expect(getWeightForHeightCriteria(60, 170, 'male'), 'normal');
      // 30 kg, 170 cm => BMI ~10.4 => underweight
      expect(getWeightForHeightCriteria(30, 170, 'male'), 'underweight');
    });
  });

  group('checkPassedCriteria', () {
    test('0-5 age group - all passed', () {
      final data = {
        'weight_criteria': 'normal',
        'height_criteria': 'normal',
        'vaccination': 'complete',
        'development': 'normal',
      };
      expect(checkPassedCriteria('0-5', data), isTrue);
    });

    test('0-5 age group - failed weight', () {
      final data = {
        'weight_criteria': 'underweight',
        'height_criteria': 'normal',
        'vaccination': 'complete',
        'development': 'normal',
      };
      expect(checkPassedCriteria('0-5', data), isFalse);
    });

    test('0-5 age group - failed vaccination', () {
      final data = {
        'weight_criteria': 'normal',
        'height_criteria': 'normal',
        'vaccination': 'incomplete',
        'development': 'normal',
      };
      expect(checkPassedCriteria('0-5', data), isFalse);
    });

    test('6-14 age group - all passed with normal oral health', () {
      final data = {
        'weight_criteria': 'normal',
        'height_criteria': 'normal',
        'vaccination': 'complete',
        'development': 'normal',
        'oral_health': 'normal',
      };
      expect(checkPassedCriteria('6-14', data), isTrue);
    });

    test('6-14 age group - passed with treated oral health', () {
      final data = {
        'weight_criteria': 'normal',
        'height_criteria': 'normal',
        'vaccination': 'complete',
        'development': 'normal',
        'oral_health': 'abnormal_treated',
      };
      expect(checkPassedCriteria('6-14', data), isTrue);
    });

    test('6-14 age group - failed oral health untreated', () {
      final data = {
        'weight_criteria': 'normal',
        'height_criteria': 'normal',
        'vaccination': 'complete',
        'development': 'normal',
        'oral_health': 'abnormal_untreated',
      };
      expect(checkPassedCriteria('6-14', data), isFalse);
    });

    test('15-18 age group - all never', () {
      final data = {
        'alcohol': 'never',
        'smoking': 'never',
        'drug_use': 'never',
      };
      expect(checkPassedCriteria('15-18', data), isTrue);
    });

    test('15-18 age group - alcohol occasional fails', () {
      final data = {
        'alcohol': 'occasional',
        'smoking': 'never',
        'drug_use': 'never',
      };
      expect(checkPassedCriteria('15-18', data), isFalse);
    });

    test('19-59 age group - all passed', () {
      final data = {
        'bmi': 22.0,
        'diabetes': 'no',
        'hypertension': 'no',
        'dependency': 'independent',
      };
      expect(checkPassedCriteria('19-59', data), isTrue);
    });

    test('19-59 age group - BMI too low', () {
      final data = {
        'bmi': 17.0,
        'diabetes': 'no',
        'hypertension': 'no',
        'dependency': 'independent',
      };
      expect(checkPassedCriteria('19-59', data), isFalse);
    });

    test('19-59 age group - BMI too high', () {
      final data = {
        'bmi': 26.0,
        'diabetes': 'no',
        'hypertension': 'no',
        'dependency': 'independent',
      };
      expect(checkPassedCriteria('19-59', data), isFalse);
    });

    test('19-59 age group - diabetes hba1c_low still passes', () {
      final data = {
        'bmi': 22.0,
        'diabetes': 'hba1c_low',
        'hypertension': 'no',
        'dependency': 'independent',
      };
      expect(checkPassedCriteria('19-59', data), isTrue);
    });

    test('19-59 age group - diabetes hba1c_high fails', () {
      final data = {
        'bmi': 22.0,
        'diabetes': 'hba1c_high',
        'hypertension': 'no',
        'dependency': 'independent',
      };
      expect(checkPassedCriteria('19-59', data), isFalse);
    });

    test('60+ age group - all passed', () {
      final data = {
        'bmi': 23.0,
        'diabetes': 'no',
        'hypertension': 'bp_controlled',
        'dependency': 'has_caregiver',
      };
      expect(checkPassedCriteria('60+', data), isTrue);
    });

    test('60+ age group - no caregiver fails', () {
      final data = {
        'bmi': 22.0,
        'diabetes': 'no',
        'hypertension': 'no',
        'dependency': 'no_caregiver',
      };
      expect(checkPassedCriteria('60+', data), isFalse);
    });

    test('unknown age group returns false', () {
      expect(checkPassedCriteria('unknown', {}), isFalse);
    });
  });

  group('CriteriaLabels', () {
    test('weightCriteria has all keys', () {
      expect(CriteriaLabels.weightCriteria.containsKey('normal'), isTrue);
      expect(CriteriaLabels.weightCriteria.containsKey('underweight'), isTrue);
      expect(CriteriaLabels.weightCriteria.containsKey('overweight'), isTrue);
    });

    test('alcohol has all keys', () {
      expect(CriteriaLabels.alcohol.containsKey('regular'), isTrue);
      expect(CriteriaLabels.alcohol.containsKey('occasional'), isTrue);
      expect(CriteriaLabels.alcohol.containsKey('never'), isTrue);
    });

    test('diabetes has all keys', () {
      expect(CriteriaLabels.diabetes.containsKey('no'), isTrue);
      expect(CriteriaLabels.diabetes.containsKey('hba1c_low'), isTrue);
      expect(CriteriaLabels.diabetes.containsKey('hba1c_high'), isTrue);
      expect(CriteriaLabels.diabetes.containsKey('other'), isTrue);
    });

    test('dependency has all keys', () {
      expect(CriteriaLabels.dependency.containsKey('independent'), isTrue);
      expect(CriteriaLabels.dependency.containsKey('has_caregiver'), isTrue);
      expect(CriteriaLabels.dependency.containsKey('no_caregiver'), isTrue);
    });
  });
}
