import 'package:get/get.dart';

import '../../../app/model/opportunities.dart';

class AttitudeQuizState {
  final Rxn<QuizSet> set = Rxn<QuizSet>();

  /// Index of the question on screen.
  final RxInt index = 0.obs;

  /// Question number to the picked letter.
  final RxMap<int, String> answers = <int, String>{}.obs;
  final RxBool finished = false.obs;
}
