import 'package:get/get.dart';

import '../../../app/service/support_guide.dart';

typedef MoodOption = ({String id, String label});

class MoodCheckState {
  /// 1, 2, 3 = the questions; 4 = the summary.
  final RxInt step = 1.obs;
  final RxnString mood = RxnString();
  final RxnString factor = RxnString();
  final RxnString need = RxnString();

  /// The AI's reading of the three answers; null while loading and when it could not answer.
  final Rxn<GuideResult> advice = Rxn<GuideResult>();
  final RxBool isAsking = false.obs;
}
