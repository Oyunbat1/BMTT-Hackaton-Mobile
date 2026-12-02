import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import 'complaint_options.dart';

class ReportFormState {
  final Rxn<ComplaintCategory> category = Rxn<ComplaintCategory>();
  final RxInt descriptionLength = 0.obs;
  final RxBool isCriminal = false.obs;

  /// On by default: a child should have to choose to give their name.
  final RxBool isAnonymous = true.obs;
  final Rx<ReportTarget> target = ReportTarget.school.obs;

  final RxBool isSubmitting = false.obs;
  final RxnString error = RxnString();

  /// Set once the server accepted the report; the page then shows the confirmation.
  final Rxn<CreatedReport> sent = Rxn<CreatedReport>();
}
