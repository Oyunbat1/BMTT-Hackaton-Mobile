import 'package:get/get.dart';

import '../../../app/model/report_model.dart';

class MyReportsState {
  final RxList<Report> reports = <Report>[].obs;
  final RxBool isLoading = false.obs;

  /// Set when the last load failed. The old list stays on screen so a flaky signal never empties it.
  final RxnString error = RxnString();
}
