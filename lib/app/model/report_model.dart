/// Mirrors the API's report JSON (see back-end/src/lib/reports.js → toReport).
class Report {
  const Report({
    required this.id,
    required this.refCode,
    required this.schoolName,
    required this.isAnonymous,
    required this.category,
    required this.severity,
    required this.entryLevel,
    required this.currentLevel,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.canAct,
    this.studentName,
    this.description,
    this.preview,
    this.location,
    this.incidentAt,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? student = json['student'] as Map<String, dynamic>?;
    final Map<String, dynamic> school = json['school'] as Map<String, dynamic>;
    return Report(
      id: json['id'] as int,
      refCode: json['refCode'] as String,
      studentName: student?['name'] as String?,
      schoolName: school['name'] as String? ?? '',
      isAnonymous: json['isAnonymous'] as bool? ?? false,
      category: json['category'] as String,
      severity: json['severity'] as String,
      description: json['description'] as String?,
      preview: json['preview'] as String?,
      location: json['location'] as String?,
      incidentAt: _date(json['incidentAt']),
      entryLevel: json['entryLevel'] as String,
      currentLevel: json['currentLevel'] as String,
      status: json['status'] as String,
      createdAt: _date(json['createdAt']) ?? DateTime.now(),
      updatedAt: _date(json['updatedAt']) ?? DateTime.now(),
      canAct: json['canAct'] as bool? ?? false,
    );
  }

  final int id;
  final String refCode;
  final String? studentName; // null when anonymous (staff view)
  final String schoolName;
  final bool isAnonymous;
  final String category;
  final String severity;
  final String? description;
  final String? preview;
  final String? location;
  final DateTime? incidentAt;
  final String entryLevel;
  final String currentLevel;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool canAct;

  String get statusLabel => statusLabels[status] ?? status;
  String get levelLabel => levelLabels[currentLevel] ?? currentLevel;
  String get categoryLabel => categoryLabels[category] ?? category;

  static DateTime? _date(dynamic v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;

  static const Map<String, String> statusLabels = <String, String>{
    'NEW': 'Шинэ',
    'SEEN': 'Үзсэн',
    'IN_PROGRESS': 'Шийдвэрлэж байна',
    'RESOLVED': 'Шийдвэрлэсэн',
    'CLOSED': 'Хаагдсан',
    'REJECTED': 'Татгалзсан',
  };

  static const Map<String, String> levelLabels = <String, String>{
    'SCHOOL': 'Сургууль',
    'BEG': 'Боловсролын газар',
    'MINISTRY': 'Яам',
  };

  static const Map<String, String> categoryLabels = <String, String>{
    'physical': 'Бие махбодын',
    'verbal': 'Үг хэллэгээр',
    'cyber': 'Цахим орчинд',
    'sexual': 'Бэлгийн',
    'social': 'Гадуурхалт',
    'other': 'Бусад',
  };
}
