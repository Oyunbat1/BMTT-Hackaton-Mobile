import 'report_model.dart';
import 'user_model.dart';

/// One thing that happened on a report, made by someone else (GET /notifications).
/// It carries no names: only the report code, so anonymous students stay anonymous.
class AppNotification {
  const AppNotification({
    required this.key,
    required this.kind,
    required this.reportId,
    required this.refCode,
    required this.category,
    required this.at,
    this.action,
    this.to,
    this.note,
    this.senderRole,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
    key: json['key'] as String,
    kind: json['kind'] as String,
    action: json['action'] as String?,
    to: json['to'] as String?,
    note: json['note'] as String?,
    senderRole: json['senderRole'] as String?,
    reportId: json['reportId'] as int,
    refCode: json['refCode'] as String,
    category: json['category'] as String? ?? 'sos',
    at: parseApiDate(json['at']) ?? DateTime.now(),
  );

  /// Stable id: "E12" (an event) or "M5" (a message). Read state is stored by this key.
  final String key;

  /// 'event' or 'message'
  final String kind;
  final String? action;
  final String? to;
  final String? note;
  final String? senderRole;
  final int reportId;
  final String refCode;
  final String category;
  final DateTime at;

  bool get isMessage => kind == 'message';

  String get categoryLabel => Report.categoryLabels[category] ?? category;

  static String _sender(String? role) => switch (role) {
    'school' => 'Сургууль',
    'beg' => 'Боловсролын газар',
    'ministry' => 'Яам',
    _ => 'Сурагч',
  };

  /// One sentence, written for whoever is reading it.
  String title(UserRole viewer) {
    if (isMessage) {
      return viewer == UserRole.student ? '${_sender(senderRole)} танд мессеж бичлээ' : 'Сурагч мессеж бичлээ';
    }
    if (viewer == UserRole.student) {
      return switch (action) {
        'SEEN' => 'Таны хүсэлтийг хүлээн авч үзлээ',
        'ESCALATED' => 'Таны хүсэлт дээд түвшинд шилжлээ: ${Report.levelLabels[to] ?? to}',
        'STATUS' => switch (to) {
          'IN_PROGRESS' => 'Таны хүсэлтийг шийдвэрлэж эхэллээ',
          'RESOLVED' => 'Таны хүсэлт шийдвэрлэгдлээ. Баталгаажуулна уу',
          'REJECTED' => 'Таны хүсэлтээс татгалзлаа',
          _ => 'Хүсэлтийн төлөв өөрчлөгдлөө',
        },
        _ => 'Хүсэлт шинэчлэгдлээ',
      };
    }
    return switch (action) {
      'CREATED' => 'Шинэ хүсэлт ирлээ',
      'ESCALATED' => 'Хүсэлт танай түвшинд шилжиж ирлээ',
      'STATUS' => 'Сурагч шийдэгдсэн гэж баталгаажууллаа',
      _ => 'Хүсэлт шинэчлэгдлээ',
    };
  }
}
