import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/app_feedback.dart';
import '../../../app/widget/emergency_call_bar.dart';
import '../../../app/widget/hearme_art.dart';
import '../../auth/view/login_widgets.dart';
import '../logic/report_form_logic.dart';
import '../state/complaint_options.dart';
import '../suite/report_form_pages.dart';
import 'report_form_widgets.dart';

/// "Гомдол гаргах": the student's report form. Mirrors the prototype's complaint form, minus the
/// photo and "contact me" controls (the backend has nothing behind them yet) and plus the
/// "who receives it" choice.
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
            ],
          ),
        ),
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

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color),
  );
}
