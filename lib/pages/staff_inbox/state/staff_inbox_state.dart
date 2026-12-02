import 'package:get/get.dart';

import '../../../app/model/report_model.dart';

/// Inbox tabs. "Хийх ажил" = still open AND at this level (the server's canAct), i.e. what this
/// school has to answer now.
enum InboxFilter {
  active('Хийх ажил'),
  all('Бүгд'),
  done('Шийдвэрлэсэн');

  const InboxFilter(this.label);

  final String label;

  static const Set<String> _open = <String>{'NEW', 'SEEN', 'IN_PROGRESS'};
  static const Set<String> _finished = <String>{'RESOLVED', 'CLOSED', 'REJECTED'};

  bool matches(Report r) => switch (this) {
    InboxFilter.active => r.canAct && _open.contains(r.status),
    InboxFilter.all => true,
    InboxFilter.done => _finished.contains(r.status),
  };
}

class StaffInboxState {
  final RxList<Report> reports = <Report>[].obs;
  final RxBool isLoading = false.obs;
  final RxnString error = RxnString();
  final Rx<InboxFilter> filter = InboxFilter.active.obs;
}
