import 'package:get/get.dart';

import '../../../app/model/report_model.dart';

class StudentHomeState {
  final RxList<Report> reports = <Report>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString error = RxnString();
}
