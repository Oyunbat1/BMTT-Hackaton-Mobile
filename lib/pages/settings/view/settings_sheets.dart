import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/model/user_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/user_avatar.dart';
import '../logic/settings_logic.dart';

/// Bottom sheets opened from the Settings tiles.
abstract class SettingsSheets {
  static Future<void> account(SettingsLogic logic) => _show('Миний бүртгэл', _Account(logic));

  static Future<void> emergencyButton() => _show(
    'Яаралтай тусламжийн товч',
    const _Paragraphs(<String>[
      'Нүүр хуудасны улаан товчийг 5 секунд дарж байхад таны сургуулийн удирдлага руу яаралтай дохио шууд очно. '
          'Утас секунд тутам чичирч тоолно, эрт тавьбал цуцлагдана.',
      'Яаралтай дохио нэртэй илгээгдэнэ, ингэснээр сургууль тан руу хурдан хүрнэ.',
      'Амь насанд аюултай үед 102 (цагдаа) эсвэл 108 (хүүхдийн тусламжийн утас) руу шууд залгаарай. '
          'Эдгээр товч нэвтрээгүй, интернетгүй үед ч ажиллана.',
    ]),
  );

  static Future<void> privacy() => _show(
    'Нууцлал ба мэдээлэл',
    const _Paragraphs(<String>[
      'Таны хүсэлтийг таны сонгосон түвшин (сургууль, Боловсролын газар эсвэл Яам)-ны хариуцсан ажилтан харна. '
          'Шийдэгдэхгүй бол дээд түвшинд шилжиж, тэндхийн ажилтан харна.',
      '"Нэрээ нууцлах" сонгосон бол ажилтанд таны нэр харагдахгүй.',
      'Мэдэгдэл (push) дээр мессежийн агуулга, нэр, тайлбар хэзээ ч гардаггүй, зөвхөн хүсэлтийн дугаар гарна.',
      'Face ID / хурууны хээ таны утсан дээр л шалгагдана. Нууц үг тань утасны нууц сан (Keychain / Keystore)-д хадгалагдана.',
      'Чат зөвхөн таны болон хүсэлтийг хариуцсан ажилтны хооронд явагдана.',
    ]),
  );

  static Future<void> _show(String title, Widget body) => Get.bottomSheet<void>(
    Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      // SafeArea inside the white sheet, so the home-indicator area stays white too.
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const SizedBox(height: 16),
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              body,
            ],
          ),
        ),
      ),
    ),
    isScrollControlled: true,
  );
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 13.5)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class _Paragraphs extends StatelessWidget {
  const _Paragraphs(this.items);

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final String t in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(t, style: const TextStyle(fontSize: 14, height: 1.45)),
          ),
      ],
    );
  }
}

/// Photo, name and email on top (students can change the photo), then the account details.
class _Account extends StatelessWidget {
  const _Account(this.logic);

  final SettingsLogic logic;

  @override
  Widget build(BuildContext context) {
    final AppUser? user = logic.user;
    final bool student = user?.isStudent ?? false;
    return Obx(() {
      final Map<String, dynamic>? p = logic.state.profile.value;
      final String missing = logic.state.profileLoading.value ? '…' : '—';
      String field(String key) => (p?[key] as String?) ?? missing;
      final bool busy = logic.state.avatarBusy.value;
      final bool hasPhoto = logic.state.avatarAt.value != null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Center(
            child: Semantics(
              button: student,
              label: student ? 'Профайл зураг солих' : null,
              child: GestureDetector(
                onTap: student && !busy ? () => _photoMenu(logic, hasPhoto) : null,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(color: Color(0xFFE6EEFF), shape: BoxShape.circle),
                      child: UserAvatar(name: user?.name ?? '', version: logic.state.avatarAt.value, size: 96),
                    ),
                    if (busy)
                      const Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: Color(0x66FFFFFF), shape: BoxShape.circle),
                          child: Center(child: CircularProgressIndicator(strokeWidth: 3)),
                        ),
                      ),
                    if (student)
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: const Icon(Icons.photo_camera_rounded, color: Colors.white, size: 17),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            user?.name ?? '—',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            field('login'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
          ),
          if (student) ...<Widget>[
            const SizedBox(height: 10),
            Center(
              child: TextButton.icon(
                onPressed: busy ? null : () => _photoMenu(logic, hasPhoto),
                icon: const Icon(Icons.edit_rounded, size: 18),
                label: Text(hasPhoto ? 'Зураг солих' : 'Зураг нэмэх'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  backgroundColor: const Color(0xFFEFF4FD),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 6),
          _Row('Үүрэг', user?.role.label ?? '—'),
          if (user?.role != UserRole.ministry) _Row('Сургууль', field('school')),
          if (student) _Row('Анги', field('className')),
          if (user?.role == UserRole.beg) _Row('Боловсролын газар', field('beg')),
          if (student) ...<Widget>[
            const SizedBox(height: 8),
            const Text(
              'Нэр, анги, сургуулийн мэдээлэл сургуулийн бүртгэлээс автоматаар ирнэ. Зөвхөн профайл зургаа өөрчилж болно.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12.5, height: 1.45),
            ),
          ],
        ],
      );
    });
  }

  static Future<void> _photoMenu(SettingsLogic logic, bool hasPhoto) async {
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
                  _MenuItem(
                    Icons.photo_camera_outlined,
                    'Камераар авах',
                    () => Get.back<ImageSource>(result: ImageSource.camera),
                  ),
                  _MenuItem(
                    Icons.photo_library_outlined,
                    'Зургийн сангаас сонгох',
                    () => Get.back<ImageSource>(result: ImageSource.gallery),
                  ),
                  if (hasPhoto)
                    _MenuItem(Icons.delete_outline_rounded, 'Зураг устгах', () {
                      Get.back<ImageSource>();
                      logic.removeAvatar();
                    }, danger: true),
                  _MenuItem(Icons.close_rounded, 'Болих', () => Get.back<ImageSource>()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (source != null) await logic.pickAvatar(source);
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem(this.icon, this.label, this.onTap, {this.danger = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final Color color = danger ? AppColors.sosText : AppColors.text;
    return ListTile(
      minTileHeight: 52,
      leading: Icon(icon, color: danger ? AppColors.sosText : AppColors.primary),
      title: Text(
        label,
        style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w600),
      ),
      onTap: onTap,
    );
  }
}
