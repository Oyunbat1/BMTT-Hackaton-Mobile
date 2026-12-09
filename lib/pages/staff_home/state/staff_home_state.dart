import 'package:get/get.dart';

class StaffHomeState {
  /// 0 Нүүр · 1 Боломж · 2 Тохиргоо
  final RxInt tab = 0.obs;

  /// Counts for the "Ирсэн хүсэлтүүд" card; null until the first load finishes.
  final RxnInt newCount = RxnInt();
  final RxnInt openCount = RxnInt();
  final RxnInt totalCount = RxnInt();

  final RxBool isLoading = false.obs;
  final RxnString error = RxnString();
}
