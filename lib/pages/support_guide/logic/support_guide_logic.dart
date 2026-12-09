import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../app/model/support_content.dart';
import '../../../app/service/support_guide.dart';
import '../state/support_guide_state.dart';
import '../suite/support_guide_pages.dart';

/// "Асуудлаа шууд бичих": the child writes freely and gets suggestions. Everything runs on the phone;
/// nothing is sent until the child opens a form and presses send there.
class SupportGuideLogic extends GetxController {
  final SupportGuideState state = SupportGuideState();
  final TextEditingController text = TextEditingController();

  @override
  void onClose() {
    text.dispose();
    super.onClose();
  }

  Future<void> analyse() async {
    if (state.isWorking.value) return;
    if (text.text.trim().isEmpty) {
      state.error.value = 'Эхлээд юу болсныг товч бичээрэй.';
      state.result.value = null;
      return;
    }
    state.isWorking.value = true;
    state.error.value = null;
    try {
      state.result.value = analyseText(text.text, await SupportContent.load());
    } finally {
      state.isWorking.value = false;
    }
  }

  void openHelpForm() => SupportGuidePages.openForm(kind: 'help', description: text.text.trim());

  void openReportForm() => SupportGuidePages.openForm(kind: 'complaint', description: text.text.trim());
}
