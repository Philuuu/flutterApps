class BloodPressureEntry {
  final int? id;
  final int systolic;
  final int diastolic;
  final int pulse;
  final DateTime measuredAt;
  final String? note;

  const BloodPressureEntry({
    this.id,
    required this.systolic,
    required this.diastolic,
    required this.pulse,
    required this.measuredAt,
    this.note,
  });

  BpCategory get category {
    if (systolic < 120 && diastolic < 80) return BpCategory.optimal;
    if (systolic < 130 && diastolic < 85) return BpCategory.normal;
    if (systolic < 140 && diastolic < 90) return BpCategory.highNormal;
    if (systolic < 160 && diastolic < 100) return BpCategory.grade1;
    if (systolic < 180 && diastolic < 110) return BpCategory.grade2;
    return BpCategory.grade3;
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'systolic': systolic,
        'diastolic': diastolic,
        'pulse': pulse,
        'measured_at': measuredAt.toIso8601String(),
        'note': note,
      };

  factory BloodPressureEntry.fromMap(Map<String, dynamic> map) =>
      BloodPressureEntry(
        id: map['id'] as int?,
        systolic: map['systolic'] as int,
        diastolic: map['diastolic'] as int,
        pulse: map['pulse'] as int,
        measuredAt: DateTime.parse(map['measured_at'] as String),
        note: map['note'] as String?,
      );

  BloodPressureEntry copyWith({
    int? id,
    int? systolic,
    int? diastolic,
    int? pulse,
    DateTime? measuredAt,
    String? note,
  }) =>
      BloodPressureEntry(
        id: id ?? this.id,
        systolic: systolic ?? this.systolic,
        diastolic: diastolic ?? this.diastolic,
        pulse: pulse ?? this.pulse,
        measuredAt: measuredAt ?? this.measuredAt,
        note: note ?? this.note,
      );
}

enum BpCategory {
  optimal,
  normal,
  highNormal,
  grade1,
  grade2,
  grade3;

  String label(bool isGerman) {
    switch (this) {
      case BpCategory.optimal:
        return isGerman ? 'Optimal' : 'Optimal';
      case BpCategory.normal:
        return isGerman ? 'Normal' : 'Normal';
      case BpCategory.highNormal:
        return isGerman ? 'Hoch-Normal' : 'High-Normal';
      case BpCategory.grade1:
        return isGerman ? 'Grad 1' : 'Grade 1';
      case BpCategory.grade2:
        return isGerman ? 'Grad 2' : 'Grade 2';
      case BpCategory.grade3:
        return isGerman ? 'Grad 3' : 'Grade 3';
    }
  }
}
