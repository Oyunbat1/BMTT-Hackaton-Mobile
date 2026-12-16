import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/model/report_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/app_feedback.dart';
import '../../../app/widget/attachment_widgets.dart';
import '../../../app/widget/emergency_call_bar.dart';
import '../../../app/widget/hearme_art.dart';
import '../../auth/view/login_widgets.dart';
import '../logic/report_form_logic.dart';
import '../state/complaint_options.dart';
import '../state/report_form_state.dart';
import '../suite/report_form_pages.dart';
import 'report_form_widgets.dart';

/// "Гомдол гаргах": the student's report form. Mirrors the prototype's complaint form, minus the
/// "contact me" control (the backend has nothing behind it yet), plus photo / voice attachments
/// and the "who receives it" choice.
class ReportFormView extends GetView<ReportFormLogic> {
  const ReportFormView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: IconButton(
            tooltip: 'Буцах',
            onPressed: ReportFormPages.back,
            icon: const Icon(Icons.arrow_back_rounded),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
      ),
      body: AppFeedback.frame(Obx(() => controller.state.sent.value == null ? _form() : _confirmation())),
    );
  }

  Widget _form() {
    return ListView(
      key: const ValueKey<String>('form'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: <Widget>[
        Semantics(
          header: true,
          child: const Text('Гомдол гаргах', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 14),
        FormPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const FieldLabel('Гомдлын төрөл', required: true),
              const SizedBox(height: 12),
              Obx(
                () => Column(
                  children: <Widget>[
                    for (final ComplaintCategory c in complaintCategories)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ChoiceCard(
                          title: c.title,
                          hint: c.hint,
                          selected: controller.state.category.value?.id == c.id,
                          onTap: () => controller.selectCategory(c),
                          surface: c.surface,
                          titleColor: c.titleColor,
                          bodyColor: c.bodyColor,
                          leading: MascotFace(mood: c.mood, halo: c.halo, size: 44),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        FormPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const FieldLabel('Юу болсон бэ?', required: true),
              const SizedBox(height: 10),
              Semantics(
                textField: true,
                label: 'Юу болсон бэ?',
                child: TextField(
                  controller: controller.description,
                  minLines: 5,
                  maxLines: 10,
                  maxLength: ReportFormLogic.maxDescription,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    hintText: 'Өөрийнхөө үгээр товч бичээрэй...',
                    hintStyle: const TextStyle(color: AppColors.hint, fontSize: 14),
                    counterText: '',
                    filled: true,
                    fillColor: AppColors.background,
                    enabledBorder: _border(AppColors.border),
                    focusedBorder: _border(AppColors.primaryLight),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        FormPanel(child: _attachments()),
        const SizedBox(height: 14),
        FormPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const FieldLabel('Хэнд илгээх вэ?'),
              const SizedBox(height: 4),
              const Text(
                'Сургуулийн удирдлагад итгэхгүй байвал өөр түвшинг сонгож болно.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5, height: 1.35),
              ),
              const SizedBox(height: 12),
              Obx(
                () => Column(
                  children: <Widget>[
                    for (final ReportTarget t in ReportTarget.values)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ChoiceCard(
                          title: t.title,
                          hint: t.hint,
                          selected: controller.state.target.value == t,
                          onTap: () => controller.selectTarget(t),
                          surface: const Color(0xFFF3F5FA),
                          titleColor: AppColors.text,
                          bodyColor: AppColors.textMuted,
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                            child: Icon(t.icon, color: AppColors.primary, size: 22),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        FormPanel(
          child: Obx(
            () => Column(
              children: <Widget>[
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: controller.state.isCriminal.value,
                  onChanged: (bool? v) => controller.setCriminal(v ?? false),
                  title: const Text(
                    'Гэмт хэргийн шинжтэй байж болзошгүй',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.visibility_off_outlined, color: AppColors.textMuted),
                  value: controller.state.isAnonymous.value,
                  onChanged: controller.setAnonymous,
                  title: const Text('Нэрээ нууцлах', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  subtitle: const Text(
                    'Багш, удирдлагад таны нэр харагдахгүй',
                    style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                _contactTile(controller),
              ],
            ),
          ),
        ),
        Obx(() {
          final String? error = controller.state.error.value;
          if (error == null) return const SizedBox(height: 16);
          return Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.sosText, fontWeight: FontWeight.w600),
              ),
            ),
          );
        }),
        Obx(
          () =>
              GradientButton(label: 'Илгээх', busy: controller.state.isSubmitting.value, onPressed: controller.submit),
        ),
        const SizedBox(height: 20),
        const Text(
          'Хүүхдийн утас, цагдаа руу залгах бол доорхи товчыг дарна уу.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 8),
        const EmergencyCallBar(),
      ],
    );
  }

  Widget _confirmation() {
    final CreatedReport sent = controller.state.sent.value!;
    final ReportTarget target = controller.state.target.value;
    return ListView(
      key: const ValueKey<String>('sent'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: <Widget>[
        Semantics(
          liveRegion: true,
          child: const Column(
            children: <Widget>[
              Icon(Icons.check_circle_rounded, size: 64, color: Color(0xFF146C43)),
              SizedBox(height: 12),
              Text(
                'Гомдол илгээгдлээ',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FormPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Хүсэлтийн дугаар', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
              const SizedBox(height: 4),
              SelectableText(
                sent.refCode,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 4),
              const Text('Энэ дугаарыг хадгалаарай.', style: TextStyle(fontSize: 13)),
              const Divider(height: 28, color: AppColors.border),
              _line('Хүлээн авагч', target.title),
              const SizedBox(height: 8),
              _line('Нэр', controller.state.isAnonymous.value ? 'Нууцалсан' : 'Нэртэй'),
              if (controller.state.attachments.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                _line('Хавсралт', '${controller.state.attachments.length - controller.state.failedUploads.value} файл'),
              ],
            ],
          ),
        ),
        if (controller.state.failedUploads.value > 0) ...<Widget>[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.sosSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF5B5AE)),
              ),
              child: Text(
                '${controller.state.failedUploads.value} хавсралт илгээгдсэнгүй. Гомдол тань хүлээн авагдсан, '
                'нэмэлт мэдээллээ чатаар бичиж болно.',
                style: const TextStyle(color: AppColors.sosText, fontSize: 13, height: 1.4),
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        const Text(
          'Хүүхдийн утас, цагдаа руу залгах бол доорхи товчыг дарна уу.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 8),
        const EmergencyCallBar(),
        const SizedBox(height: 20),
        GradientButton(label: 'Нүүр хуудас руу', onPressed: ReportFormPages.back),
      ],
    );
  }

  Widget _line(String label, String value) => Row(
    children: <Widget>[
      Expanded(
        child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
      ),
      Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
    ],
  );

  /// "Зураг, дуу хавсаргах": photo and voice buttons, then what was added.
  Widget _attachments() {
    return Obx(() {
      final List<DraftAttachment> items = controller.state.attachments.toList();
      final List<DraftAttachment> photos = items.where((DraftAttachment a) => !a.isAudio).toList();
      final List<DraftAttachment> voices = items.where((DraftAttachment a) => a.isAudio).toList();
      final bool recording = controller.state.isRecording.value;
      final bool full = !controller.canAttach;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const FieldLabel('Зураг, дуу хавсаргах'),
          const SizedBox(height: 4),
          Text(
            'Заавал биш. Болсон зүйлийн зураг эсвэл дуу бичлэг нэмж болно (${ReportFormLogic.maxAttachments} хүртэл).',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5, height: 1.35),
          ),
          const SizedBox(height: 12),
          if (recording)
            _recordingBar()
          else
            Row(
              children: <Widget>[
                Expanded(
                  child: _AttachButton(
                    icon: Icons.add_a_photo_outlined,
                    label: 'Зураг нэмэх',
                    onTap: full ? null : _photoMenu,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _AttachButton(
                    icon: Icons.mic_none_rounded,
                    label: 'Дуу бичих',
                    onTap: full ? null : controller.toggleRecording,
                  ),
                ),
              ],
            ),
          if (photos.isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: <Widget>[
                for (int i = 0; i < photos.length; i++)
                  PhotoThumb(
                    image: MemoryImage(photos[i].bytes),
                    label: 'Зураг ${i + 1}',
                    onRemove: () => controller.removeAttachment(photos[i]),
                  ),
              ],
            ),
          ],
          for (int i = 0; i < voices.length; i++)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: AudioTile(
                key: ValueKey<String>(voices[i].path!),
                path: voices[i].path,
                label: 'Дуу бичлэг ${i + 1}',
                onRemove: () => controller.removeAttachment(voices[i]),
              ),
            ),
        ],
      );
    });
  }

  /// Shown while recording: a red dot, the time, and a stop button.
  Widget _recordingBar() {
    final int s = controller.state.recordSeconds.value;
    return Semantics(
      liveRegion: true,
      label: 'Дуу бичиж байна',
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        decoration: BoxDecoration(
          color: AppColors.sosSurface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFF5B5AE)),
        ),
        child: Row(
          children: <Widget>[
            const _PulseDot(),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Бичиж байна · ${clock(Duration(seconds: s))}',
                style: const TextStyle(color: AppColors.sosText, fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
            FilledButton.icon(
              onPressed: controller.stopRecording,
              icon: const Icon(Icons.stop_rounded, size: 20),
              label: const Text('Зогсоох'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.sos,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 44),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _photoMenu() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final ImageSource? source = await Get.bottomSheet<ImageSource>(
      SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ListTile(
                    minTileHeight: 52,
                    leading: const Icon(Icons.photo_camera_outlined, color: AppColors.primary),
                    title: const Text('Камераар авах', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    onTap: () => Get.back<ImageSource>(result: ImageSource.camera),
                  ),
                  ListTile(
                    minTileHeight: 52,
                    leading: const Icon(Icons.photo_library_outlined, color: AppColors.primary),
                    title: const Text(
                      'Зургийн сангаас сонгох',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    onTap: () => Get.back<ImageSource>(result: ImageSource.gallery),
                  ),
                  ListTile(
                    minTileHeight: 52,
                    leading: const Icon(Icons.close_rounded, color: AppColors.primary),
                    title: const Text('Болих', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    onTap: () => Get.back<ImageSource>(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (source != null) await controller.addPhoto(source);
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color),
  );
}

class _AttachButton extends StatelessWidget {
  const _AttachButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onTap != null;
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        backgroundColor: enabled ? const Color(0xFFEFF4FD) : AppColors.background,
        side: BorderSide(color: enabled ? const Color(0xFFC9D8F5) : AppColors.border),
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Red recording dot that fades in and out (steady when the OS asks for less motion).
class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Widget dot = SizedBox(
      width: 12,
      height: 12,
      child: DecoratedBox(
        decoration: BoxDecoration(color: AppColors.sos, shape: BoxShape.circle),
      ),
    );
    if (MediaQuery.disableAnimationsOf(context)) return dot;
    return FadeTransition(opacity: Tween<double>(begin: 0.3, end: 1).animate(_c), child: dot);
  }
}

/// "Надтай эргэн холбогдож болно": usable only with a saved number and a named report.
Widget _contactTile(ReportFormLogic controller) {
  final String? phone = controller.state.phone.value;
  final bool anonymous = controller.state.isAnonymous.value;
  final bool usable = phone != null && !anonymous;
  return CheckboxListTile(
    contentPadding: EdgeInsets.zero,
    controlAffinity: ListTileControlAffinity.leading,
    value: usable && controller.state.allowContact.value,
    onChanged: usable ? (bool? v) => controller.setAllowContact(v ?? false) : null,
    title: const Text('Надтай эргэн холбогдож болно', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
    subtitle: phone == null
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Утасны дугаар бүртгэлгүй.', style: TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
              TextButton.icon(
                onPressed: () => _addPhone(controller),
                icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
                label: const Text(
                  'Миний бүртгэлд утасны дугаар нэмэх',
                  style: TextStyle(fontWeight: FontWeight.w700, decoration: TextDecoration.underline),
                ),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 44)),
              ),
            ],
          )
        : Text(
            anonymous ? 'Нэрээ нууцалсан үед дугаар харагдахгүй' : 'Багш, удирдлагад $phone дугаар харагдана',
            style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted),
          ),
  );
}

/// Adds the phone number to the account without leaving the form.
Future<void> _addPhone(ReportFormLogic controller) {
  final TextEditingController text = TextEditingController();
  final RxnString error = RxnString();
  final RxBool busy = false.obs;
  Future<void> save() async {
    busy.value = true;
    error.value = await controller.savePhone(text.text);
    busy.value = false;
    if (error.value == null) {
      Get.back<void>();
      AppFeedback.success('Хадгалагдлаа');
    }
  }

  return Get.dialog<void>(
    Obx(
      () => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Утасны дугаар', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
        content: TextField(
          controller: text,
          autofocus: true,
          keyboardType: TextInputType.phone,
          autocorrect: false,
          onSubmitted: (_) => save(),
          decoration: InputDecoration(errorText: error.value, errorMaxLines: 2, hintText: 'Жишээ нь: 88112233'),
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Get.back<void>(), child: const Text('Болих')),
          FilledButton(onPressed: busy.value ? null : save, child: const Text('Хадгалах')),
        ],
      ),
    ),
  );
}
