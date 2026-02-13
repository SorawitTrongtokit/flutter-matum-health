class HealthRecord {
  final String id;
  final String residentId;
  final String houseId;
  final String recordDate;
  final String ageGroup;
  final double weight;
  final double height;
  final double? bmi;

  // กลุ่ม 0-5 ปี
  final String? weightCriteria; // 'normal' | 'underweight' | 'overweight'
  final String? heightCriteria; // 'normal' | 'short' | 'tall'
  final String? weightForHeight; // 'normal' | 'underweight' | 'overweight'
  final String? vaccination; // 'complete' | 'incomplete'
  final String? development; // 'normal' | 'delayed_referred' | 'delayed'
  final String? ironSupplement; // 'received' | 'not_received'

  // กลุ่ม 6-14 ปี
  final String? oralHealth; // 'normal' | 'abnormal_treated' | 'abnormal_untreated' | 'not_checked'

  // กลุ่ม 15-18 ปี
  final String? alcohol; // 'regular' | 'occasional' | 'never'
  final String? smoking; // 'regular' | 'occasional' | 'never'
  final String? drugUse; // 'used' | 'using' | 'never'

  // กลุ่ม 19-59 และ 60+ ปี
  final String? diabetes; // 'no' | 'hba1c_low' | 'hba1c_high' | 'other'
  final String? hypertension; // 'no' | 'bp_controlled' | 'bp_uncontrolled'
  final String? dependency; // 'independent' | 'has_caregiver' | 'no_caregiver'

  final bool? passedCriteria;
  final String? notes;

  const HealthRecord({
    required this.id,
    required this.residentId,
    required this.houseId,
    required this.recordDate,
    required this.ageGroup,
    required this.weight,
    required this.height,
    this.bmi,
    this.weightCriteria,
    this.heightCriteria,
    this.weightForHeight,
    this.vaccination,
    this.development,
    this.ironSupplement,
    this.oralHealth,
    this.alcohol,
    this.smoking,
    this.drugUse,
    this.diabetes,
    this.hypertension,
    this.dependency,
    this.passedCriteria,
    this.notes,
  });

  factory HealthRecord.fromJson(Map<String, dynamic> json) {
    return HealthRecord(
      id: json['id'] as String,
      residentId: json['resident_id'] as String,
      houseId: json['house_id'] as String,
      recordDate: json['record_date'] as String,
      ageGroup: json['age_group'] as String,
      weight: (json['weight'] as num).toDouble(),
      height: (json['height'] as num).toDouble(),
      bmi: (json['bmi'] as num?)?.toDouble(),
      weightCriteria: json['weight_criteria'] as String?,
      heightCriteria: json['height_criteria'] as String?,
      weightForHeight: json['weight_for_height'] as String?,
      vaccination: json['vaccination'] as String?,
      development: json['development'] as String?,
      ironSupplement: json['iron_supplement'] as String?,
      oralHealth: json['oral_health'] as String?,
      alcohol: json['alcohol'] as String?,
      smoking: json['smoking'] as String?,
      drugUse: json['drug_use'] as String?,
      diabetes: json['diabetes'] as String?,
      hypertension: json['hypertension'] as String?,
      dependency: json['dependency'] as String?,
      passedCriteria: json['passed_criteria'] as bool?,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'resident_id': residentId,
      'house_id': houseId,
      'record_date': recordDate,
      'age_group': ageGroup,
      'weight': weight,
      'height': height,
      'bmi': bmi,
      'weight_criteria': weightCriteria,
      'height_criteria': heightCriteria,
      'weight_for_height': weightForHeight,
      'vaccination': vaccination,
      'development': development,
      'iron_supplement': ironSupplement,
      'oral_health': oralHealth,
      'alcohol': alcohol,
      'smoking': smoking,
      'drug_use': drugUse,
      'diabetes': diabetes,
      'hypertension': hypertension,
      'dependency': dependency,
      'passed_criteria': passedCriteria,
      'notes': notes,
    };
  }

  HealthRecord copyWith({
    String? id,
    String? residentId,
    String? houseId,
    String? recordDate,
    String? ageGroup,
    double? weight,
    double? height,
    double? bmi,
    String? weightCriteria,
    String? heightCriteria,
    String? weightForHeight,
    String? vaccination,
    String? development,
    String? ironSupplement,
    String? oralHealth,
    String? alcohol,
    String? smoking,
    String? drugUse,
    String? diabetes,
    String? hypertension,
    String? dependency,
    bool? passedCriteria,
    String? notes,
  }) {
    return HealthRecord(
      id: id ?? this.id,
      residentId: residentId ?? this.residentId,
      houseId: houseId ?? this.houseId,
      recordDate: recordDate ?? this.recordDate,
      ageGroup: ageGroup ?? this.ageGroup,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      bmi: bmi ?? this.bmi,
      weightCriteria: weightCriteria ?? this.weightCriteria,
      heightCriteria: heightCriteria ?? this.heightCriteria,
      weightForHeight: weightForHeight ?? this.weightForHeight,
      vaccination: vaccination ?? this.vaccination,
      development: development ?? this.development,
      ironSupplement: ironSupplement ?? this.ironSupplement,
      oralHealth: oralHealth ?? this.oralHealth,
      alcohol: alcohol ?? this.alcohol,
      smoking: smoking ?? this.smoking,
      drugUse: drugUse ?? this.drugUse,
      diabetes: diabetes ?? this.diabetes,
      hypertension: hypertension ?? this.hypertension,
      dependency: dependency ?? this.dependency,
      passedCriteria: passedCriteria ?? this.passedCriteria,
      notes: notes ?? this.notes,
    );
  }
}
