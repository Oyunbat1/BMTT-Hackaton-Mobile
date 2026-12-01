import 'package:get/get.dart';

import '../../../app/model/report_model.dart';

class StaffInboxState {
  final RxList<Report> reports = <Report>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString error = RxnString();

  /// null = all statuses
  final RxnString statusFilter = RxnString();
}
