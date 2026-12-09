import 'package:get/get.dart';

class StudentHomeState {
  /// 0 Нүүр · 1 Миний хүсэлт · 2 Боломж · 3 Тохиргоо
  final RxInt tab = 0.obs;

  /// False while the home's first data (the notification count) is loading: the home then shows
  /// its shimmering skeleton instead of the greeting and cards.
  final RxBool ready = false.obs;
}
