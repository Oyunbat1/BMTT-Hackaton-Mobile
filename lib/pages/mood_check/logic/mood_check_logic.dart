import 'package:get/get.dart';

import '../../../app/model/support_content.dart';
import '../../../app/model/user_model.dart';
import '../../../app/service/auth_service.dart';
import '../../../app/service/support_guide.dart';
import '../state/mood_check_state.dart';

/// "Сэтгэл санаагаа таних": three questions and a kind summary. The server's AI reads the three answers
/// and picks a tip and a psychologist from the app's own list; it keeps nothing. Without it (offline, no
/// key) the fixed sentences below answer, as in the prototype.
class MoodCheckLogic extends GetxController {
  final MoodCheckState state = MoodCheckState();

  bool get isTeacher => Get.find<AuthService>().user.value?.role != UserRole.student;

  static const List<MoodOption> moods = <MoodOption>[
    (id: 'calm', label: 'Тайван'),
    (id: 'happy', label: 'Баяртай'),
    (id: 'worried', label: 'Санаа зовсон'),
    (id: 'angry', label: 'Ууртай'),
    (id: 'sad', label: 'Гунигтай'),
    (id: 'tired', label: 'Ядарсан'),
    (id: 'unsure', label: 'Сайн мэдэхгүй байна'),
  ];

  List<MoodOption> get factors => <MoodOption>[
    (id: 'study_or_work', label: isTeacher ? 'Ажил' : 'Хичээл'),
    (id: 'peers_or_colleagues', label: isTeacher ? 'Хамт олон' : 'Найз нөхөд'),
    (id: 'family', label: 'Гэр бүл'),
    (id: 'other', label: 'Бусад'),
    (id: 'unsure', label: 'Сайн мэдэхгүй байна'),
  ];

  static const List<MoodOption> needs = <MoodOption>[
    (id: 'rest', label: 'Түр амрах'),
    (id: 'organize_thoughts', label: 'Бодлоо цэгцлэх'),
    (id: 'talk_someone', label: 'Хэн нэгэнтэй ярилцах'),
    (id: 'unsure', label: 'Одоохондоо мэдэхгүй байна'),
  ];

  String get question => switch (state.step.value) {
    1 => 'Өнөөдөр ямар мэдрэмж давамгайлж байна вэ?',
    2 => 'Үүнд юу хамгийн их нөлөөлөв?',
    3 => 'Одоо юу хэрэгтэй санагдаж байна вэ?',
    _ => 'Өнөөдрийн мэдрэмж',
  };

  List<MoodOption> get options => switch (state.step.value) {
    1 => moods,
    2 => factors,
    _ => needs,
  };

  RxnString get _answer => switch (state.step.value) {
    1 => state.mood,
    2 => state.factor,
    _ => state.need,
  };

  String? get selected => _answer.value;

  bool get canContinue => selected != null;

  void choose(String id) => _answer.value = id;

  void next() {
    if (!canContinue) return;
    state.step.value += 1;
    if (state.step.value == 4) _ask();
  }

  Future<void> _ask() async {
    state.advice.value = null;
    state.isAsking.value = true;
    try {
      final String answers =
          'Сэтгэл санааны шалгалтын хариулт. Өнөөдрийн мэдрэмж: $moodLabel. '
          'Нөлөөлсөн зүйл: $factorLabel. Одоо хэрэгтэй зүйл: $needLabel.'
          // A good day needs a kind word, not a psychologist.
          '${feelsFine ? ' Мэдрэмж эерэг, тусламж хүсээгүй: зөвлөмж, сэтгэл зүйч санал болгох шаардлагагүй.' : ''}';
      final SupportContent content = await SupportContent.load();
      final GuideAi? ai = await askGuideAi(answers, content, teacher: isTeacher);
      // Answered again or left while waiting: drop the late reply.
      if (ai != null && state.step.value == 4) {
        state.advice.value = analyseText(answers, content, teacher: isTeacher, ai: ai);
      }
    } finally {
      state.isAsking.value = false;
    }
  }

  /// Returns false on the first question, so the screen closes.
  bool back() {
    if (state.step.value == 1) return false;
    state.step.value -= 1;
    return true;
  }

  void restart() {
    state.mood.value = null;
    state.factor.value = null;
    state.need.value = null;
    state.advice.value = null;
    state.step.value = 1;
  }

  bool get feelsFine =>
      (state.mood.value == 'calm' || state.mood.value == 'happy') && state.need.value != 'talk_someone';

  static String _labelOf(List<MoodOption> list, String? id) =>
      list.where((MoodOption o) => o.id == id).firstOrNull?.label ?? '';

  String get moodLabel => _labelOf(moods, state.mood.value);
  String get factorLabel => _labelOf(factors, state.factor.value);
  String get needLabel => _labelOf(needs, state.need.value);

  String get _moodWord => switch (state.mood.value) {
    'calm' => 'тайван',
    'happy' => 'баяртай',
    'worried' => 'санаа зовсон',
    'angry' => 'ууртай',
    'sad' => 'гунигтай',
    'tired' => 'ядарсан',
    _ => 'яг ямар мэдрэмж төрж байгаагаа хараахан тодорхойлоогүй',
  };

  String get _factorSentence => switch (state.factor.value) {
    'study_or_work' =>
      isTeacher
          ? 'ажилтай холбоотой нөхцөл байдал илүү нөлөөлсөн байна'
          : 'хичээлтэй холбоотой зүйл илүү нөлөөлсөн байна',
    'peers_or_colleagues' =>
      isTeacher ? 'хамт олонтой холбоотой харилцаа илүү нөлөөлсөн байна' : 'найз нөхдийн харилцаа илүү нөлөөлсөн байна',
    'family' => 'гэр бүлтэй холбоотой нөхцөл байдал илүү нөлөөлсөн байна',
    'other' => 'бусад нөхцөл байдал илүү нөлөөлсөн байна',
    _ => 'юу нөлөөлснийг одоогоор сайн анзаараагүй байна',
  };

  String get _needSentence => switch (state.need.value) {
    'rest' => 'Түр амсхийж, амрахад бага зэрэг цаг гаргаарай.',
    'organize_thoughts' => 'Бодлоо тайван цэгцэлж, юу чухал байгаагаа аажуухан хараарай.',
    'talk_someone' =>
      isTeacher
          ? 'Итгэлтэй хамт олон, удирдлага эсвэл сэтгэл зүйчтэй ярилцах цаг гаргаарай.'
          : 'Доорх товчоор тусламж хүсэх маягтыг нээж, итгэлтэй хүн эсвэл хариуцагчтай ярилцаарай.',
    _ => 'Яг одоо ямар алхам хийхээ шийдэх гэж яарах шаардлагагүй, мэдрэмжээ анзаарсан нь хангалттай.',
  };

  /// "Өнөөдөр чамд [mood] мэдрэмж давамгайлж, [factor]. [need]"
  ({String before, String bold, String after}) get summary =>
      (before: 'Өнөөдөр чамд ', bold: _moodWord, after: ' мэдрэмж давамгайлж, $_factorSentence. $_needSentence');

  /// Only students can open the help form; staff have no form of their own yet.
  bool get offersHelpForm => !isTeacher && state.need.value == 'talk_someone';
}
