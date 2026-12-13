import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../model/report_model.dart';

/// Scroll controller for a report page whose chat sits at the bottom. A new message or the typing
/// bubble scrolls into view when the reader is already near the bottom, so reading the report
/// above is never interrupted. Call [dispose] in onClose.
class ChatScroll {
  ChatScroll(RxList<ReportMessage> messages, RxBool otherTyping) : _count = messages.length {
    _workers = <Worker>[
      ever(messages, (List<ReportMessage> list) {
        final bool grew = list.length > _count;
        _count = list.length;
        if (grew && _nearBottom) _toBottom();
      }),
      ever(otherTyping, (bool typing) {
        if (typing && _nearBottom) _toBottom();
      }),
    ];
  }

  final ScrollController controller = ScrollController();
  late final List<Worker> _workers;
  int _count;

  /// Checked before the new content is laid out, so its height doesn't count.
  bool get _nearBottom =>
      controller.hasClients && controller.position.maxScrollExtent - controller.position.pixels < 160;

  /// After the next layout, glide to the end. Used directly after the user sends.
  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!controller.hasClients) return;
    controller.animateTo(
      controller.position.maxScrollExtent,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  });

  void toBottom() => _toBottom();

  void dispose() {
    for (final Worker w in _workers) {
      w.dispose();
    }
    controller.dispose();
  }
}
