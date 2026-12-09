import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../app/service/api_client.dart';
import '../../../app/service/report_service.dart';
import '../state/complaint_options.dart';
import '../state/report_form_state.dart';

class ReportFormLogic extends GetxController {
  /// The server rejects descriptions shorter than this.
  static const int minDescription = 5;
  static const int maxDescription = 5000;

  final ReportFormState state = ReportFormState();
  final ReportService _reports = Get.find<ReportService>();
  final TextEditingController description = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    // Text handed over by "Асуудлаа шууд бичих", so the child does not type it twice.
    final Object? args = Get.arguments;
    if (args is Map && args['description'] is String) {
      description.text = args['description'] as String;
      state.descriptionLength.value = description.text.trim().length;
    }
    description.addListener(() {
      state.descriptionLength.value = description.text.trim().length;
      state.error.value = null;
    });
  }

  @override
  void onClose() {
    description.dispose();
    super.onClose();
  }

  void selectCategory(ComplaintCategory category) {
    state.category.value = category;
    state.error.value = null;
  }

  void selectTarget(ReportTarget target) => state.target.value = target;

  void setCriminal(bool value) => state.isCriminal.value = value;

  void setAnonymous(bool value) => state.isAnonymous.value = value;

  /// Says what is missing instead of silently disabling the button.
  String? get missing {
    if (state.category.value == null) return 'Гомдлын төрлөө сонгоно уу';
    if (state.descriptionLength.value < minDescription) {
      return 'Юу болсныг дор хаяж $minDescription тэмдэгтээр бичнэ үү';
    }
    return null;
  }

  Future<void> submit() async {
    if (state.isSubmitting.value) return;
    final String? problem = missing;
    if (problem != null) {
      state.error.value = problem;
      return;
    }
    state.isSubmitting.value = true;
    state.error.value = null;
    try {
      state.sent.value = await _reports.create(
        category: state.category.value!.apiValue,
        severity: state.isCriminal.value ? 'high' : 'medium',
        description: description.text.trim(),
        targetLevel: state.target.value.apiValue,
        isAnonymous: state.isAnonymous.value,
      );
    } on ApiException catch (e) {
      state.error.value = e.message;
    } finally {
      state.isSubmitting.value = false;
    }
  }
}
