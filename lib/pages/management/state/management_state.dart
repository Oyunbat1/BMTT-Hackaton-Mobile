import 'package:get/get.dart';

import '../../../app/model/report_model.dart';

enum StatusGroup {
  all('Бүгд', <String>{}),
  fresh('Шинэ', <String>{'NEW'}),
  reviewing('Хянаж буй', <String>{'SEEN', 'IN_PROGRESS'}),
  done('Шийдвэрлэсэн', <String>{'RESOLVED', 'CLOSED'}),
  rejected('Татгалзсан', <String>{'REJECTED'});

  const StatusGroup(this.label, this.statuses);

  final String label;
  final Set<String> statuses;

  bool matches(Report r) => this == StatusGroup.all || statuses.contains(r.status);
}

enum Breakdown {
  category('Төрөл'),
  location('Байршил');

  const Breakdown(this.label);

  final String label;
}

class ManagementState {
  final RxList<Report> reports = <Report>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString error = RxnString();
  final Rx<StatusGroup> filter = StatusGroup.all.obs;
  final Rx<Breakdown> breakdown = Breakdown.category.obs;
}
