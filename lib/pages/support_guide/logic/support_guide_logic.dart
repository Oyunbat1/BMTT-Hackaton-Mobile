import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../app/model/support_content.dart';
import '../../../app/service/api_client.dart';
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
      GuideAi? ai;
      try {
        final Map<String, dynamic> json = await Get.find<ApiClient>()
            .post('/guide', <String, String>{'text': written.length > 4000 ? written.substring(0, 4000) : written})
            .timeout(const Duration(seconds: 20));
        ai = GuideAi.fromJson(json);
      } catch (_) {
        // Offline, slow, or the server has no AI key: the keywords on the phone answer.
      }
      state.result.value = analyseText(written, await SupportContent.load(), ai: ai);
    } finally {
      state.isWorking.value = false;
    }
  }

  void openHelpForm() => SupportGuidePages.openForm(kind: 'help', description: text.text.trim());

  void openReportForm() => SupportGuidePages.openForm(kind: 'complaint', description: text.text.trim());
}
