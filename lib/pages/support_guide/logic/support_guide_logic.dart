import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../app/model/support_content.dart';
import '../../../app/service/support_guide.dart';
import '../state/support_guide_state.dart';
import '../suite/support_guide_pages.dart';

/// "Асуудлаа шууд бичих": the child writes freely and gets suggestions. The server's AI reads the text and
/// does not keep it; if it cannot be reached, the phone's own keywords answer. Nothing reaches the school
/// until the child opens a form and presses send there.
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
      final String written = text.text.trim();
      final SupportContent content = await SupportContent.load();
      // Null when offline, slow, or the server has no AI key: the keywords on the phone answer then.
      final GuideAi? ai = await askGuideAi(written, content);
      state.result.value = analyseText(written, content, ai: ai);
    } finally {
      state.isWorking.value = false;
    }
  }

  void openHelpForm() => SupportGuidePages.openForm(kind: 'help', description: text.text.trim());

  void openReportForm() => SupportGuidePages.openForm(kind: 'complaint', description: text.text.trim());
}
