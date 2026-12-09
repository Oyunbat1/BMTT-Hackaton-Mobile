import '../../../app/model/opportunities.dart';

/// "a", "a болон b", "a, b болон c", as the prototype joins approach names.
String joinMn(List<String> items) => switch (items.length) {
  0 => '',
  1 => items.first,
  2 => '${items[0]} болон ${items[1]}',
  _ => '${items.sublist(0, items.length - 1).join(', ')} болон ${items.last}',
};

/// Tally of one finished quiz: how often each approach was picked, which ones came out on top, and one
/// of the person's own answers as an example. Same rules as the prototype.
class QuizResult {
  QuizResult._(this.counts, this.max, this.topTags, this.example);

  factory QuizResult.of(QuizSet set, Map<int, String> answers) {
    final Map<String, int> counts = <String, int>{for (final String t in set.tags) t: 0};
    final List<QuizExample> picked = <QuizExample>[];
    for (final QuizQuestion q in set.questions) {
      final String? letter = answers[q.number];
      if (letter == null) continue;
      for (final QuizOption o in q.options) {
        if (o.letter != letter) continue;
        counts[o.tag] = (counts[o.tag] ?? 0) + 1;
        picked.add((questionNumber: q.number, scenario: q.scenario, optionText: o.text, tag: o.tag));
      }
    }
    final int max = counts.values.fold(0, (int a, int b) => b > a ? b : a);
    final List<String> top = set.tags.where((String t) => counts[t] == max).toList();
    QuizExample? example;
    for (final QuizExample e in picked) {
      if (e.tag == top.first) {
        example = e;
        break;
      }
    }
    return QuizResult._(counts, max, top, example ?? (picked.isEmpty ? null : picked.first));
  }

  final Map<String, int> counts;
  final int max;
  final List<String> topTags;
  final QuizExample? example;

  String summary(QuizSet set, {required bool teacher}) {
    final String you = teacher ? 'Та' : 'чи';
    if (topTags.length == 1) {
      return 'Эдгээр нөхцөлд $you ${set.meta[topTags.first]!.phrase} сонголтыг илүү олон удаа ($max/10) сонголоо.';
    }
    final String names = joinMn(topTags.map((String t) => set.meta[t]!.phrase).toList());
    return 'Эдгээр нөхцөлд $you $names сонголтуудыг ${teacher ? 'тэнцүү' : 'адил'} олон удаа (тус бүр $max/10) сонголоо.';
  }

  /// A question to think about from another side. Teachers only.
  String teacherReflection(QuizSet set) {
    if (topTags.length == 1) {
      switch (topTags.first) {
        case 'clarify':
          return 'Та эхлээд мэдээллээ нягтлахыг олон удаа сонголоо. Энэ нөхцөлд шийдвэрт өртөх сурагч эсвэл багшийн саналыг хэзээ сонсох вэ?';
        case 'action':
          return 'Та шууд бодит алхам хийж туршихыг олон удаа сонголоо. Түр зогсоод нөхцөлөө нягтлах эсвэл сурагч, хамт олны саналыг эхэлж сонсох нь ямар үед илүү тустай байх вэ?';
        case 'dialogue':
          return 'Та ярилцаж ойлголцохыг олон удаа сонголоо. Ярилцлагын дараа нөхцөлийг баримтаар нягтлах эсвэл дараагийн тодорхой алхмыг хэрхэн баталгаажуулах вэ?';
        case 'collaborate':
          return 'Та хамт олон, мэргэжилтэнтэй хамтран шийдэхийг олон удаа сонголоо. Бусдад хандахаасаа өмнө өөрөө ямар ажиглалт эсвэл жижиг алхмыг түрүүлж хийж болох вэ?';
      }
    }
    final String names = joinMn(topTags.map((String t) => set.meta[t]!.phrase).toList());
    final String other = set.tags.firstWhere(
      (String t) => !topTags.contains(t),
      orElse: () => set.tags.reduce((String a, String b) => counts[b]! < counts[a]! ? b : a),
    );
    if (topTags.contains(other)) {
      return 'Та $names хандлагыг тэнцүү олон удаа сонголоо. Тухайн нөхцөлд аль алхмыг хамгийн түрүүнд, аль алхмыг дараа нь хэрэглэхээ юунд тулгуурлан шийддэг вэ?';
    }
    return 'Та $names хандлагыг тэнцүү олон удаа сонголоо. Эдгээр нөхцөлд ${set.meta[other]!.phrase} талаас нэмж харвал шийдвэр хэрхэн өөрчлөгдөх вэ?';
  }
}

typedef QuizExample = ({int questionNumber, String scenario, String optionText, String tag});
