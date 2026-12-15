import 'package:get/get.dart';

import '../model/support_content.dart';
import 'api_client.dart';

/// "Асуудлаа шууд бичих": suggests the help form, the complaint form, tips and a psychologist from what
/// the user wrote. The server's AI reads the text ([GuideAi], back-end /api/guide); without it (offline, no
/// key) the keywords below decide, on the phone. The danger check always runs on the phone as well.
/// The keyword part is a port of the prototype's helper, with its negation check fixed for Cyrillic.
enum RequestKind { help, report, both }

/// What the server's AI understood from the text.
class GuideAi {
  const GuideAi({
    required this.isEmergency,
    required this.kind,
    required this.topics,
    required this.labels,
    required this.summary,
    this.picks = const <String>[],
  });

  factory GuideAi.fromJson(Map<String, dynamic> json) => GuideAi(
    isEmergency: json['isEmergency'] as bool,
    kind: RequestKind.values.byName(json['kind'] as String),
    topics: (json['topics'] as List<dynamic>).cast<String>().where(_topics.contains).toList(),
    labels: (json['labels'] as List<dynamic>).cast<String>().take(3).toList(),
    summary: json['summary'] as String,
    picks: (json['picks'] as List<dynamic>? ?? <dynamic>[]).cast<String>(),
  );

  final bool isEmergency;
  final RequestKind kind;

  /// Most fitting first; only the three topics the videos and psychologists are filed under.
  final List<String> topics;
  final List<String> labels;
  final String summary;

  /// Ids of the tips ("vid-…") and the psychologist ("psy-…") the AI chose from the app's own list.
  final List<String> picks;
}

/// Asks the server's AI about [text], giving it the tips and psychologists this user can be shown so it
/// recommends only from them. Null when it cannot answer (offline, slow, no key): callers fall back.
Future<GuideAi?> askGuideAi(String text, SupportContent content, {bool teacher = false}) async {
  final String role = teacher ? 'teacher' : 'student';
  try {
    final Map<String, dynamic> json = await Get.find<ApiClient>()
        .post('/guide', <String, Object>{
          'text': text.length > 4000 ? text.substring(0, 4000) : text,
          'items': <Map<String, String>>[
            for (final SupportVideo v in content.videos.where((SupportVideo v) => v.targetRole == role))
              <String, String>{
                'id': v.id,
                'text': <String>[
                  'Зөвлөмж: ${v.title}',
                  'Сэдэв: ${v.topicLabel}. Хэнд: ${v.audienceLabel}',
                  v.description,
                  ...v.takeaways,
                  for (final ({String heading, String line}) s in v.steps) '${s.heading}: ${s.line}',
                ].join('\n'),
              },
            for (final Psychologist p in content.psychologists.where((Psychologist p) => p.servesRole(role)))
              <String, String>{
                'id': p.id,
                'text': <String>[
                  'Сэтгэл зүйч: ${p.title}',
                  'Чиглэл: ${p.specialization}. Хэнд: ${p.audienceLabel}. ${p.formatLabel}. ${p.feeLabel}',
                  p.shortBio,
                  for (final AdvicePost a in p.advicePosts) 'Нийтлэл (${a.topicTag}): ${a.title}. ${a.summary}',
                ].join('\n'),
              },
          ],
        })
        .timeout(const Duration(seconds: 20));
    return GuideAi.fromJson(json);
  } catch (_) {
    return null;
  }
}

const List<String> _topics = <String>['bullying_violence', 'stress_management', 'who_to_ask'];

class GuideResult {
  const GuideResult({
    required this.isEmergency,
    required this.kind,
    required this.topicLabels,
    required this.summary,
    required this.helpReason,
    required this.reportReason,
    required this.videos,
    this.psychologist,
  });

  /// The text suggests danger right now (self-harm, a weapon, being hurt now).
  final bool isEmergency;
  final RequestKind kind;
  final List<String> topicLabels;
  final String summary;
  final String helpReason;
  final String reportReason;
  final List<({SupportVideo video, String reason})> videos;
  final ({Psychologist psychologist, String reason})? psychologist;
}

class _Rule {
  const _Rule(this.label, this.topic, this.keywords);

  final String label;
  final String topic;
  final List<String> keywords;
}

const List<_Rule> _rules = <_Rule>[
  _Rule('дээрэлхэлт', 'bullying_violence', <String>['дээрэлх', 'дарамт', 'шогло', 'гадуурх', 'доромж', 'хараа']),
  _Rule('хүчирхийлэл', 'bullying_violence', <String>['хүчирхийл', 'зод', 'цохи', 'алгад', 'түлх', 'заналх', 'гэмтээ']),
  _Rule('стресс', 'stress_management', <String>['стресс', 'шалгалт', 'хичээлээс болоод', 'ядар', 'ядраа', 'туйлд']),
  _Rule('сэтгэл түгшил', 'stress_management', <String>[
    'түгш',
    'айдас',
    'айж',
    'санаа зов',
    'тайвшир',
    'гуниг',
    'уйл',
    'нойр',
  ]),
  _Rule('ажлын ачаалал', 'stress_management', <String>['ачаалал', 'ажлын стресс', 'бичиг цаас', 'ядаргаа']),
  _Rule('үл ойлголцол', 'who_to_ask', <String>['үл ойлголц', 'маргаан', 'хэрэлд', 'муудалц', 'харилцаа', 'ганцаард']),
  _Rule('найздаа туслах', 'who_to_ask', <String>['найз маань', 'найздаа', 'найзын', 'найз нөхөд']),
  _Rule('дэмжлэг хайх', 'who_to_ask', <String>[
    'яримаар',
    'ярилц',
    'зөвлөгөө',
    'зөвлөлд',
    'сэтгэл зүйч',
    'тусламж',
    'дэмжлэг',
  ]),
  _Rule('аюулгүй байдал', 'bullying_violence', <String>[
    'аюулгүй байдал',
    'аюултай',
    'аюулд',
    'аюул тулгар',
    'эрсдэл',
    'эвдэр',
    'зөрчил',
  ]),
];

const List<String> _helpWords = <String>[
  'зөвлөгөө', 'зөвлө', 'зөвлөлд', 'яримаар', 'ярилц', 'сэтгэл', 'сэтгэл зүйч', 'дэмжлэг', 'гуниг', 'ганцаард', //
  'стресс', 'түгш', 'айдас', 'айж', 'санаа зов', 'уйл', 'тусламж ав', 'тусламж хүс', 'тусал', 'сонсох', //
  'тайвшир', 'ядар', 'ядраа', 'ачаалал', 'яах вэ', 'яахаа', 'яавал', 'шалгалт',
];
const List<String> _reportWords = <String>[
  'гомдол', 'мэдэгд', 'шалгуул', 'шалгаж', 'шалгах', 'шалгаад', 'шалгаач', 'арга хэмжээ', 'хариуцлага', 'зогсоо', //
  'болсон явд', 'болсон зүйл', 'дээрэлх', 'дарамт', 'доромж', 'харааж', 'хараасан', 'хараал', 'хүчирхийл', //
  'ялгаварл', 'зодсон', 'цохисон', 'алгадсан', 'түлхсэн', 'хулгай', 'мөнгө ав', 'эвдэл', 'зөрчил', 'гомдоо', //
  'зохисгүй', 'аюулгүй байдал',
];
const List<String> _strongHelp = <String>[
  'яримаар байна',
  'ярилцмаар',
  'зөвлөгөө авмаар',
  'тайвширмаар',
  'сэтгэл зүйчтэй уулзмаар',
  'дэмжлэг авмаар',
];
const List<String> _strongReport = <String>[
  'шалгуулмаар',
  'гомдол гаргамаар',
  'мэдэгдмээр',
  'арга хэмжээ ав',
  'зогсоомоор',
  'байнга дээрэлх',
];

final List<RegExp> _danger = <RegExp>[
  RegExp(r'амиа\s*хорл', caseSensitive: false),
  RegExp(r'өөрийгөө\s*гэмт', caseSensitive: false),
  RegExp(r'үхмээр', caseSensitive: false),
  RegExp(r'одоо\s*(?:яг\s*)?(цохи|зод|хөө|дайр|түгж|гэмтээ)', caseSensitive: false),
  RegExp(r'(хутга|зэвсэг|цус\s*гар)', caseSensitive: false),
  RegExp(r'амь\s*нас', caseSensitive: false),
  RegExp(r'зугтаж\s*чадахгүй', caseSensitive: false),
  RegExp(r'яаралтай\s*(авра|тусла|аюул)', caseSensitive: false),
  RegExp(r'аюулд\s*ор', caseSensitive: false),
  RegExp(r'аюул\s*(тулгар|учир|нүүрл)', caseSensitive: false),
  RegExp(r'шууд\s*аюул', caseSensitive: false),
  RegExp(r'аюултай\s*(нөхцөл|байдал)', caseSensitive: false),
  RegExp(r'(цохиж|зодож|боож|гэмтээж)\s*байна', caseSensitive: false),
];

/// A word ending that negates it ("…гүй", "…хгүй").
final RegExp _negativeEnding = RegExp(
  r'(гүй|аагүй|ээгүй|оогүй|өөгүй|мааргүй|мээргүй|мооргүй|мөөргүй|хгүй|дэггүй|даггүй)$',
);

/// A following word that negates the one before ("биш", "үгүй"…). Ends at a non-letter, so it works for Cyrillic.
final RegExp _negationWord = RegExp(
  r'^(биш|үгүй|алга|байхгүй|хэрэггүй|болоогүй|гараагүй|байгаагүй|хүсэхгүй|хүсмээргүй)(?![\p{L}\p{N}])',
  unicode: true,
);

final RegExp _edgePunctuation = RegExp(r'^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$', unicode: true);

String _clean(String w) => w.replaceAll(_edgePunctuation, '');

/// Lower-cases and removes e-mails and phone numbers so they never count as words.
String _normalise(String text) => text
    .replaceAll(RegExp(r'\b[\w.+-]+@[\w-]+\.[\w.-]+\b'), ' ')
    .replaceAll(RegExp(r'(?:\+?976[\s-]?)?\b\d{4}[\s-]?\d{4}\b'), ' ')
    .replaceAll(RegExp(r'\b\d{5,}\b'), ' ')
    .toLowerCase()
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

List<String> _segments(String text) => text
    .split(RegExp(r'[,.;!?\n]+|\s+(?:гэхдээ|харин|бөгөөд|тэгээд)\s+', caseSensitive: false))
    .map((String s) => s.trim())
    .where((String s) => s.isNotEmpty)
    .toList();

/// How many of [keywords] appear in [segment] without being negated.
int _count(String segment, List<String> keywords) {
  final List<String> words = segment.split(RegExp(r'\s+')).where((String w) => w.isNotEmpty).toList();
  int hits = 0;
  for (final String k in keywords) {
    if (k.contains(' ')) {
      final int at = segment.indexOf(k);
      if (at == -1) continue;
      final String rest = segment.substring(at + k.length).trim();
      final String next = rest.split(RegExp(r'\s+')).first;
      if (_negativeEnding.hasMatch(next) || _negationWord.hasMatch(rest)) continue;
      hits += 1;
    } else {
      for (int i = 0; i < words.length; i++) {
        final String w = _clean(words[i]);
        if (!w.contains(k) || _negativeEnding.hasMatch(w)) continue;
        final String next = i + 1 < words.length ? _clean(words[i + 1]) : '';
        if (!(_negationWord.hasMatch(next) || _negativeEnding.hasMatch(next))) {
          hits += 1;
          break;
        }
      }
    }
  }
  return hits;
}

/// True when a danger phrase in [segment] is negated ("цохиж байгаа юм биш").
bool _dangerNegated(String segment, RegExp pattern) {
  final RegExpMatch? m = pattern.firstMatch(segment);
  if (m == null) return false;
  final String after = segment.substring(m.end);
  final String first = after.startsWith(RegExp(r'\S')) ? _clean(after.split(RegExp(r'\s+')).first) : '';
  final List<String> rest = after.substring(first.length).trim().split(RegExp(r'\s+'));
  final String second = _clean(rest.isEmpty ? '' : rest.first);
  return _negativeEnding.hasMatch(m.group(0)!) ||
      (first.isNotEmpty && _negativeEnding.hasMatch(first)) ||
      _negationWord.hasMatch(second) ||
      _negativeEnding.hasMatch(second);
}

String _videoReason(SupportVideo v, bool teacher) => switch (v.topic) {
  'stress_management' =>
    teacher
        ? 'Ажлын ачаалал, стрессээ зохицуулах богино аргачлалтай тул тохирно.'
        : 'Стресс, түгшүүрээ богино хугацаанд тайвшруулах дасгалтай тул тохирно.',
  'bullying_violence' =>
    teacher
        ? 'Дарамт, зөрчлийн шинжийг таньж сурагчийг аюулгүй дэмжих алхамтай тул тохирно.'
        : 'Дээрэлхэлт, дарамтын үед өөрийгөө болон найзаа хамгаалах 3 алхмыг харуулдаг тул тохирно.',
  _ =>
    teacher
        ? 'Хүнд нөхцөлд сурагчийг тохирох дэмжлэгийн сувагт холбох зураглалтай тул тохирно.'
        : 'Өөртөө эсвэл найздаа хэзээ, хэнээс дэмжлэг авахыг энгийнээр тайлбарладаг тул тохирно.',
};

String _psychologistReason(Psychologist p, String topic, bool teacher) => switch (topic) {
  'bullying_violence' =>
    teacher
        ? '${p.audienceLabel} зориулсан тул эмзэг кэйс болон сэтгэл хөдлөлийн дэмжлэгт тохирно.'
        : 'Дээрэлхэлт, харилцааны сэргэлтийн чиглэлээр сурагчидтай ажилладаг тул тохирно.',
  'stress_management' =>
    teacher
        ? 'Багшийн ажлын стресс, ядаргааг зохицуулах чиглэлээр цаг авах боломжтой тул тохирно.'
        : 'Шалгалт, хичээлийн стресс болон сэтгэл түгшлийг бууруулахад тусалдаг тул тохирно.',
  _ =>
    '${p.audienceLabel} зориулсан чиглэлтэй бөгөөд ${p.formatLabel.toLowerCase()} хэлбэрээр уулзах боломжтой тул тохирно.',
};

/// Null when [text] is empty. With [ai] its reading replaces the keyword scores.
GuideResult? analyseText(String text, SupportContent content, {bool teacher = false, GuideAi? ai}) {
  final String trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  final String role = teacher ? 'teacher' : 'student';
  final List<String> segments = _segments(_normalise(trimmed));

  // Either one is enough: a missed emergency costs more than a false one.
  final bool emergency =
      (ai?.isEmergency ?? false) ||
      segments.any((String s) => _danger.any((RegExp p) => p.hasMatch(s) && !_dangerNegated(s, p)));

  final Map<String, int> scores = <String, int>{'bullying_violence': 0, 'stress_management': 0, 'who_to_ask': 0};
  final List<String> labels = <String>[];
  for (final _Rule rule in _rules) {
    final int n = segments.fold(0, (int sum, String s) => sum + _count(s, rule.keywords));
    if (n > 0) {
      scores[rule.topic] = scores[rule.topic]! + n;
      if (!labels.contains(rule.label) && labels.length < 3) labels.add(rule.label);
    }
  }

  int help = 0, report = 0;
  for (final String s in segments) {
    help += _count(s, _helpWords) + _count(s, _strongHelp) * 2;
    report += _count(s, _reportWords) + _count(s, _strongReport) * 2;
  }
  final RequestKind kind = ai != null
      ? ai.kind
      : help > 0 && report == 0
      ? RequestKind.help
      : report > 0 && help == 0
      ? RequestKind.report
      : help >= report + 2 && report <= 1
      ? RequestKind.help
      : report >= help + 2 && help <= 1
      ? RequestKind.report
      : RequestKind.both;

  final List<String> ranked =
      ai?.topics ??
      (scores.keys.where((String t) => scores[t]! > 0).toList()
        ..sort((String a, String b) => scores[b]!.compareTo(scores[a]!)));

  final List<({SupportVideo video, String reason})> videos = <({SupportVideo video, String reason})>[];
  ({Psychologist psychologist, String reason})? psychologist;
  if (ranked.isNotEmpty) {
    final List<SupportVideo> mine = content.videos.where((SupportVideo v) => v.targetRole == role).toList();
    SupportVideo? pick(String topic, [String? notId]) =>
        mine.where((SupportVideo v) => v.topic == topic && v.id != notId).firstOrNull;
    final SupportVideo? first = pick(ranked.first);
    if (first != null) videos.add((video: first, reason: _videoReason(first, teacher)));
    final SupportVideo? second = ranked.length > 1
        ? pick(ranked[1], first?.id)
        : (videos.length == 1 && ranked.first != 'who_to_ask' ? pick('who_to_ask', first?.id) : null);
    if (second != null) videos.add((video: second, reason: _videoReason(second, teacher)));

    final List<Psychologist> fits = content.psychologists.where((Psychologist p) => p.servesRole(role)).toList();
    Psychologist? byId(String id) => fits.where((Psychologist p) => p.id == id).firstOrNull;
    final Psychologist? p = switch (ranked.first) {
      'bullying_violence' => byId('psy-enkhtuya') ?? byId('psy-nomin') ?? fits.firstOrNull,
      'stress_management' =>
        teacher ? byId('psy-maral') ?? byId('psy-temuulen') : byId('psy-temuulen') ?? fits.firstOrNull,
      _ => teacher ? byId('psy-maral') ?? byId('psy-temuulen') : byId('psy-enkhtuya') ?? byId('psy-temuulen'),
    };
    if (p != null) psychologist = (psychologist: p, reason: _psychologistReason(p, ranked.first, teacher));

    // The AI's own picks from the list win over the topic defaults above, where it made any.
    final List<String> picks = ai?.picks ?? const <String>[];
    final List<SupportVideo> picked = <SupportVideo>[
      for (final String id in picks) ...mine.where((SupportVideo v) => v.id == id),
    ];
    if (picked.isNotEmpty) {
      videos
        ..clear()
        ..addAll(picked.take(2).map((SupportVideo v) => (video: v, reason: _videoReason(v, teacher))));
    }
    final Psychologist? chosen = picks.map(byId).nonNulls.firstOrNull;
    if (chosen != null) {
      psychologist = (psychologist: chosen, reason: _psychologistReason(chosen, ranked.first, teacher));
    }
  }

  return GuideResult(
    isEmergency: emergency,
    kind: kind,
    topicLabels: ai != null && ai.labels.isNotEmpty
        ? ai.labels
        : labels.isEmpty
        ? <String>['дэмжлэг хайх']
        : labels,
    summary: emergency
        ? 'Шууд аюулын шинж илэрсэн тул яаралтай дугааруудыг эхэнд харууллаа.'
        : ai != null
        ? ai.summary
        : switch (kind) {
            RequestKind.help =>
              'Таны бичвэрээс ярилцах, зөвлөгөө ба сэтгэл зүйн дэмжлэг авах хэрэгцээ давамгайлж байна.',
            RequestKind.report =>
              'Таны бичвэрээс болсон явдлыг мэдэгдэж, шалгуулан арга хэмжээ авах зорилго давамгайлж байна.',
            RequestKind.both =>
              'Ярилцах, зөвлөгөө авах эсвэл болсон явдлыг мэдэгдэх аль нь илүү тохирохыг доорх хоёр сонголтоос сонгоорой.',
          },
    helpReason: teacher
        ? 'Ажлын ачаалал, зөвлөгөө эсвэл дэмжлэг авах хэрэгцээнд «Тусламж хүсэх» маягт тохиромжтой.'
        : 'Ярилцах, зөвлөгөө эсвэл сэтгэл зүйн дэмжлэг авахад «Тусламж хүсэх» маягт тохиромжтой.',
    reportReason:
        'Болсон явдлыг албан ёсоор мэдэгдэж, шалгуулан арга хэмжээ авахуулахад «Гомдол гаргах» маягт тохиромжтой.',
    videos: videos,
    psychologist: psychologist,
  );
}
