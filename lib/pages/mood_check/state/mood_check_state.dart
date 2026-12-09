import 'package:get/get.dart';

typedef MoodOption = ({String id, String label});

class MoodCheckState {
  /// 1, 2, 3 = the questions; 4 = the summary.
  final RxInt step = 1.obs;
  final RxnString mood = RxnString();
  final RxnString factor = RxnString();
  final RxnString need = RxnString();
}
