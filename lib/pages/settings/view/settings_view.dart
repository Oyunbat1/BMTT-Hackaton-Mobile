import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/model/user_model.dart';
import '../../../app/service/push_service.dart';
import '../../../app/service/sos_prefs.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/logout_dialog.dart';
import '../../../app/widget/page_title_bar.dart';
import '../../../app/widget/user_avatar.dart';
import '../logic/settings_logic.dart';
import '../suite/settings_pages.dart';
import 'settings_sheets.dart';

class SettingsView extends GetView<SettingsLogic> {
  const SettingsView({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    if (!await confirmLogout(context)) return;
    await controller.logout();
    SettingsPages.goLogin();
  }

  /// Testers' check: what this phone knows about its push setup, with a copy button.
  static Future<void> _pushStatus() async {
    Get.dialog<void>(const Center(child: CircularProgressIndicator()), barrierDismissible: false);
    final String text = await Get.find<PushService>().status();
    Get.back<void>(); // loading
    await Get.dialog<void>(
      AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Push төлөв'),
        content: SingleChildScrollView(child: SelectableText(text, style: const TextStyle(fontSize: 12))),
        actions: <Widget>[
          TextButton(
            onPressed: () => Clipboard.setData(ClipboardData(text: text)),
            child: const Text('Хуулах'),
          ),
          TextButton(onPressed: () => Get.back<void>(), child: const Text('Хаах')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppUser? user = controller.user;
    final SosPrefs prefs = Get.find<SosPrefs>();
    // A function so the Obx below rebuilds it when the biometric switch changes.
    List<_Tile> tiles() => <_Tile>[
      _Tile(
        Icons.person_outline_rounded,
        'Миний бүртгэл',
        user?.name ?? '',
        () => SettingsSheets.account(controller),
        leading: UserAvatar(name: user?.name ?? '', version: controller.state.avatarAt.value, size: 42),
      ),
      if (user?.isStudent ?? false)
        _Tile(
          Icons.gpp_maybe_outlined,
          'Яаралтай тусламжийн товч',
          SosPrefs.holdLabel(prefs.holdSeconds.value),
          SettingsSheets.emergencyButton,
          danger: true,
        )
      else
        _Tile(
          Icons.volume_up_outlined,
          'Яаралтай дохионы дуу',
          SosPrefs.sounds[prefs.alertSound.value] ?? '',
          SettingsSheets.alertSound,
          danger: true,
        ),
      if (user?.isStudent ?? false)
        _Tile(
          Icons.school_outlined,
          'Сургуульдаа хэнд хандах вэ?',
          'Багш, нийгмийн ажилтан, сэтгэл зүйч',
          () => SettingsSheets.schoolContacts(controller),
        ),
      if (controller.bio.available)
        _Tile(
          controller.bio.label == 'Face ID' ? Icons.face_rounded : Icons.fingerprint_rounded,
          '${controller.bio.label}-аар нэвтрэх',
          controller.bio.enabled.value ? 'Асаалттай' : 'Унтраалттай',
          controller.toggleBiometric,
        ),
      _Tile(Icons.menu_book_outlined, 'Аппын заавар', 'PDF заавар нээх', SettingsPages.openGuide),
      _Tile(Icons.shield_outlined, 'Нууцлал ба мэдээлэл', 'Аюулгүй байдлын тайлбар', SettingsSheets.privacy),
      _Tile(Icons.notifications_active_outlined, 'Push төлөв', 'Мэдэгдлийн оношилгоо', _pushStatus),
      _Tile(Icons.logout_rounded, 'Гарах', 'Системээс гарах', () => _confirmLogout(context)),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          const PageTitleBar(title: 'Тохиргоо'),
          const SizedBox(height: 14),
          Semantics(
            textField: true,
            label: 'Тохиргоо хайх',
            child: TextField(
              onChanged: controller.search,
              decoration: InputDecoration(
                hintText: 'Тохиргоо хайх',
                hintStyle: const TextStyle(color: AppColors.hint, fontSize: 14),
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.hint),
                filled: true,
                fillColor: Colors.white,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.primaryLight, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Obx(() {
            final String q = controller.state.query.value;
            final List<_Tile> shown = tiles()
                .where((_Tile t) => '${t.title} ${t.subtitle}'.toLowerCase().contains(q))
                .toList();
            return LayoutBuilder(
              builder: (BuildContext context, BoxConstraints box) => Wrap(
                spacing: 12,
                runSpacing: 12,
                children: shown.map((_Tile t) => SizedBox(width: (box.maxWidth - 12) / 2, child: t)).toList(),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.icon, this.title, this.subtitle, this.onTap, {this.danger = false, this.leading});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;

  /// Replaces the icon tile (the profile photo on "Миний бүртгэл").
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 140),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  leading ??
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: danger ? AppColors.sosSurface : const Color(0xFFE6EEFF),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(icon, color: danger ? AppColors.sos : AppColors.primary, size: 21),
                      ),
                  const SizedBox(height: 22),
                  Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, height: 1.3)),
                  const SizedBox(height: 3),
                  Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
