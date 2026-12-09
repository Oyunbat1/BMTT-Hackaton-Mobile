import 'package:get/get.dart';

import '../../../app/model/opportunities.dart';
import '../../../app/model/user_model.dart';
import '../../../app/service/auth_service.dart';
import '../state/attitude_quiz_state.dart';
import 'quiz_result.dart';

/// "Quiz асуулт": ten everyday scenarios, one approach per answer, then a short summary of which
/// approaches came up most. Nothing is saved or sent.
class AttitudeQuizLogic extends GetxController {
  final AttitudeQuizState state = AttitudeQuizState();

  bool get isTeacher => Get.find<AuthService>().user.value?.role != UserRole.student;

  @override
  void onInit() {
    super.onInit();
    Opportunities.load().then((Opportunities o) => state.set.value = isTeacher ? o.teacherQuiz : o.studentQuiz);
  }

  int get total => state.set.value?.questions.length ?? 10;

  QuizQuestion? get question {
    final QuizSet? set = state.set.value;
    return set == null ? null : set.questions[state.index.value];
  }

  String? get selected {
    final QuizQuestion? q = question;
    return q == null ? null : state.answers[q.number];
  }

  QuizResult? get result {
    final QuizSet? set = state.set.value;
    return set == null ? null : QuizResult.of(set, state.answers);
  }

  void choose(String letter) {
    final QuizQuestion? q = question;
    if (q != null) state.answers[q.number] = letter;
  }

  void next() {
    if (selected == null) return;
    if (state.index.value < total - 1) {
      state.index.value++;
    } else {
      state.finished.value = true;
    }
  }

  /// False when already at the first question, so the screen closes instead.
  bool back() {
    if (state.finished.value) {
      state.finished.value = false;
      state.index.value = total - 1;
      return true;
    }
    if (state.index.value == 0) return false;
    state.index.value--;
    return true;
  }

  void restart() {
    state.answers.clear();
    state.index.value = 0;
    state.finished.value = false;
  }
}
