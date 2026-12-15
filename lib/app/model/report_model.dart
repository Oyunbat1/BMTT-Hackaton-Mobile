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
    this.studentPhone,
    this.description,
    this.preview,
    this.location,
    this.incidentAt,
    this.latitude,
    this.longitude,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? student = json['student'] as Map<String, dynamic>?;
    final Map<String, dynamic> school = json['school'] as Map<String, dynamic>;
    return Report(
      id: json['id'] as int,
      refCode: json['refCode'] as String,
      studentName: student?['name'] as String?,
      studentPhone: student?['phone'] as String?,
      schoolName: school['name'] as String? ?? '',
      isAnonymous: json['isAnonymous'] as bool? ?? false,
      // Null on SOS alerts made from the web dashboard (older API versions sent it as is).
      category: json['category'] as String? ?? 'sos',
      severity: json['severity'] as String? ?? 'medium',
      description: json['description'] as String?,
      preview: json['preview'] as String?,
      location: json['location'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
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
  final String? studentPhone; // the student's own number from Settings; null when anonymous or not set
  final String schoolName;
  final bool isAnonymous;
  final String category;
  final String severity;
  final String? description;
  final String? preview;
  final String? location;

  /// GPS position sent with an emergency alert (only when the student turned it on).
  final double? latitude;
  final double? longitude;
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

  /// What the student reads: a brand-new report is "sent", not "new".
  String get studentStatusLabel => status == 'NEW' ? 'Илгээгдсэн' : statusLabel;

  /// "high" is sent when the student ticks "Гэмт хэргийн шинжтэй байж болзошгүй".
  String get severityLabel => switch (severity) {
    'high' => 'Өндөр',
    'low' => 'Бага',
    _ => 'Дунд',
  };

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
    // Categories of the web dashboard's form (heybro-dash/lib/constants.js).
    'sos': 'Яаралтай дохио',
    'talk': 'Ярилцах хүсэлт',
    'advice': 'Зөвлөгөө авах',
    'need_help': 'Тусламж хэрэгтэй',
    'unsure': 'Тодорхойгүй',
    'bullying': 'Дээрэлхэлт, дарамт',
    'mistreatment': 'Зүй бус харилцаа',
    'school_safety': 'Орчны аюулгүй байдал',
  };
}

/// What `POST /reports` returns: the new id and the code the student keeps.
class CreatedReport {
  const CreatedReport({required this.id, required this.refCode});

  final int id;
  final String refCode;
}

DateTime? parseApiDate(dynamic v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;

/// One step of a report's history (GET /reports/:id → timeline).
class ReportEvent {
  const ReportEvent({required this.action, required this.at, this.from, this.to, this.note});

  factory ReportEvent.fromJson(Map<String, dynamic> json) => ReportEvent(
    action: json['action'] as String,
    from: json['from'] as String?,
    to: json['to'] as String?,
    note: json['note'] as String?,
    at: parseApiDate(json['at']) ?? DateTime.now(),
  );

  final String action;
  final String? from;
  final String? to;
  final String? note;
  final DateTime at;

  String get title => switch (action) {
    'CREATED' => 'Хүсэлт илгээгдлээ',
    'SEEN' => 'Хүлээн авч үзлээ',
    'STATUS' => 'Төлөв: ${Report.statusLabels[to] ?? to}',
    'ESCALATED' => 'Дээд түвшинд шилжлээ: ${Report.levelLabels[to] ?? to}',
    _ => action,
  };
}

/// A message between the student and the level handling the report.
/// The API sends the sender's role, never a name, so anonymous students stay anonymous.
class ReportMessage {
  const ReportMessage({
    required this.id,
    required this.senderRole,
    required this.isMine,
    required this.body,
    required this.createdAt,
    this.reaction,
  });

  factory ReportMessage.fromJson(Map<String, dynamic> json) => ReportMessage(
    id: json['id'] as int,
    senderRole: json['senderRole'] as String,
    isMine: json['isMine'] as bool? ?? false,
    body: json['body'] as String,
    reaction: json['reaction'] as String?,
    createdAt: parseApiDate(json['createdAt']) ?? DateTime.now(),
  );

  final int id;
  final String senderRole;
  final bool isMine;
  final String body;

  /// One emoji put on the message by either side, or null.
  final String? reaction;
  final DateTime createdAt;

  /// "Та" for your own messages, otherwise who wrote it (a role, never a name).
  String get senderLabel => isMine
      ? 'Та'
      : switch (senderRole) {
          'student' => 'Сурагч',
          'school' => 'Сургууль',
          'beg' => 'Боловсролын газар',
          'ministry' => 'Яам',
          _ => senderRole,
        };
}

class ReportDetail {
  const ReportDetail({required this.report, required this.timeline, this.attachments = const <ReportAttachment>[]});

  final Report report;
  final List<ReportEvent> timeline;
  final List<ReportAttachment> attachments;
}

/// A photo or voice recording the student attached. [url] is a path under the API host
/// (e.g. /api/reports/12/attachments/3) and needs the Bearer token.
class ReportAttachment {
  const ReportAttachment({required this.id, required this.kind, required this.url});

  factory ReportAttachment.fromJson(Map<String, dynamic> json) =>
      ReportAttachment(id: json['id'] as int, kind: json['kind'] as String, url: json['url'] as String);

  final int id;
  final String kind;
  final String url;

  bool get isImage => kind == 'image';
  bool get isAudio => kind == 'audio';
}
