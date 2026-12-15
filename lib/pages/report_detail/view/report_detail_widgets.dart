import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../app/model/report_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/app_feedback.dart';

final DateFormat _time = DateFormat('yyyy.MM.dd · HH:mm');

/// White rounded section with an optional heading.
class DetailPanel extends StatelessWidget {
  const DetailPanel({super.key, required this.child, this.title});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (title != null) ...<Widget>[
            Semantics(
              header: true,
              child: Text(title!, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

/// "label ........ value" row.
class InfoLine extends StatelessWidget {
  const InfoLine(this.label, this.value, {super.key, this.onTap});

  final String label;
  final String value;

  /// Makes the value a link (a phone number that dials).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (onTap != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
            ),
            TextButton.icon(
              onPressed: onTap,
              icon: const Icon(Icons.call_rounded, size: 16),
              label: Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(48, 44),
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One step of the report's history, with a dot on a vertical line.
class TimelineStep extends StatelessWidget {
  const TimelineStep({super.key, required this.event, required this.isLast});

  final ReportEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final String? note = event.note?.trim();
    return MergeSemantics(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              width: 22,
              child: Column(
                children: <Widget>[
                  const SizedBox(height: 4),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  ),
                  if (!isLast) Expanded(child: Container(width: 2, color: AppColors.border)),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(event.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    Text(_time.format(event.at), style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    if (note != null && note.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(note, style: const TextStyle(fontSize: 13, height: 1.35)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A chat message: the student's on the right in blue, staff on the left.
class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message, this.onReact});

  final ReportMessage message;

  /// Null hides the reactions in the long-press menu (closed report, read-only level).
  final void Function(ReportMessage message, String emoji)? onReact;

  static const List<String> reactions = <String>['👍', '❤️', '😂', '😮', '😢', '🙏'];

  /// Long press: reactions on top, then "copy".
  void _menu() {
    Get.bottomSheet<void>(
      SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (onReact != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: <Widget>[
                        for (final String e in reactions)
                          Semantics(
                            button: true,
                            selected: message.reaction == e,
                            label: 'Хариу үйлдэл $e',
                            child: InkResponse(
                              onTap: () {
                                Get.back<void>();
                                onReact!(message, e);
                              },
                              radius: 28,
                              child: Container(
                                width: 48,
                                height: 48,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: message.reaction == e ? const Color(0xFFE6EEFF) : null,
                                ),
                                child: Text(e, style: const TextStyle(fontSize: 26)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ListTile(
                  leading: const Icon(Icons.copy_rounded, color: AppColors.primary),
                  title: const Text('Хуулах', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: message.body));
                    Get.back<void>();
                    AppFeedback.success('Хуулагдлаа');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool mine = message.isMine;
    final String? reaction = message.reaction;
    return Semantics(
      label:
          '${message.senderLabel}: ${message.body}. ${_time.format(message.createdAt)}'
          '${reaction == null ? '' : '. Хариу үйлдэл $reaction'}',
      hint: 'Удаан дарвал хуулах, хариу үйлдэл үзүүлэх цэс нээгдэнэ',
      onLongPress: _menu,
      excludeSemantics: true,
      child: GestureDetector(
        onLongPress: _menu,
        child: Align(
          alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                margin: EdgeInsets.only(bottom: reaction == null ? 10 : 2),
                constraints: const BoxConstraints(maxWidth: 300),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: mine ? AppColors.primary : const Color(0xFFF1F4FA),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(mine ? 18 : 4),
                    bottomRight: Radius.circular(mine ? 4 : 18),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      message.senderLabel,
                      style: TextStyle(
                        color: mine ? Colors.white : AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      message.body,
                      style: TextStyle(color: mine ? Colors.white : AppColors.text, fontSize: 14, height: 1.35),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _time.format(message.createdAt),
                      style: TextStyle(color: mine ? Colors.white : AppColors.hint, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (reaction != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(reaction, style: const TextStyle(fontSize: 15)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Явц": the report's history as a vertical timeline.
class TimelinePanel extends StatelessWidget {
  const TimelinePanel({super.key, required this.events});

  final List<ReportEvent> events;

  @override
  Widget build(BuildContext context) {
    return DetailPanel(
      title: 'Явц',
      child: Column(
        children: <Widget>[
          for (int i = 0; i < events.length; i++) TimelineStep(event: events[i], isLast: i == events.length - 1),
        ],
      ),
    );
  }
}

/// "Харилцан яриа": the message thread. Shared by the student and staff screens.
class ConversationPanel extends StatelessWidget {
  const ConversationPanel({super.key, required this.messages, this.otherTyping = false, this.onReact});

  final List<ReportMessage> messages;
  final void Function(ReportMessage message, String emoji)? onReact;

  /// The other side is typing: shows a "Бичиж байна…" bubble under the thread.
  final bool otherTyping;

  @override
  Widget build(BuildContext context) {
    return DetailPanel(
      title: 'Харилцан яриа',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (messages.isEmpty && !otherTyping)
            const Text('Одоогоор мессеж алга.', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
          for (final ReportMessage m in messages) MessageBubble(message: m, onReact: onReact),
          if (otherTyping) const TypingBubble(),
        ],
      ),
    );
  }
}

/// Grey bubble with three bouncing dots, on the other side's (left) edge.
class TypingBubble extends StatefulWidget {
  const TypingBubble({super.key});

  @override
  State<TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<TypingBubble> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.of(context).disableAnimations ? _c.stop() : _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: 'Нөгөө тал бичиж байна',
      excludeSemantics: true,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          decoration: const BoxDecoration(
            color: Color(0xFFF1F4FA),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(4),
              bottomRight: Radius.circular(18),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AnimatedBuilder(
                animation: _c,
                builder: (BuildContext context, Widget? _) => Row(
                  children: List<Widget>.generate(3, (int i) {
                    // Each dot rises in turn, a third of a cycle apart.
                    final double t = (_c.value - i / 3) % 1;
                    final double lift = _c.isAnimating && t < 0.5 ? (0.25 - (t - 0.25) * (t - 0.25)) * 16 : 0;
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      width: 7,
                      height: 7,
                      transform: Matrix4.translationValues(0, -lift, 0),
                      decoration: const BoxDecoration(color: AppColors.hint, shape: BoxShape.circle),
                    );
                  }),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'Бичиж байна…',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Text box + send button pinned under the thread (it rides above the keyboard).
class MessageComposer extends StatelessWidget {
  const MessageComposer({
    super.key,
    required this.draft,
    required this.onSend,
    required this.isSending,
    required this.error,
    required this.maxLength,
  });

  final TextEditingController draft;
  final VoidCallback onSend;
  final RxBool isSending;
  final RxnString error;
  final int maxLength;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(22),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Obx(() {
                final String? message = error.value;
                if (message == null) return const SizedBox.shrink();
                return Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(message, style: const TextStyle(color: AppColors.sosText, fontSize: 13)),
                  ),
                );
              }),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: Semantics(
                      textField: true,
                      label: 'Мессеж бичих',
                      child: TextField(
                        controller: draft,
                        minLines: 1,
                        maxLines: 4,
                        maxLength: maxLength,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: 'Мессеж бичих...',
                          hintStyle: const TextStyle(color: AppColors.hint, fontSize: 14),
                          counterText: '',
                          filled: true,
                          fillColor: AppColors.background,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          enabledBorder: _border(AppColors.border),
                          focusedBorder: _border(AppColors.primaryLight),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Obx(
                    () => IconButton.filled(
                      tooltip: 'Илгээх',
                      onPressed: isSending.value ? null : onSend,
                      icon: isSending.value
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.send_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
