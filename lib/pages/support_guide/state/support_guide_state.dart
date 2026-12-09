import 'package:get/get.dart';

import '../../../app/service/support_guide.dart';

class SupportGuideState {
  final Rxn<GuideResult> result = Rxn<GuideResult>();
  final RxnString error = RxnString();
  final RxBool isWorking = false.obs;
}
