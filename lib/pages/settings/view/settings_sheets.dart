import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/model/user_model.dart';
import '../../../app/service/sos_prefs.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/app_feedback.dart';
import '../../../app/widget/user_avatar.dart';
import '../logic/settings_logic.dart';

/// Bottom sheets opened from the Settings tiles.
abstract class SettingsSheets {
  static Future<void> account(SettingsLogic logic) => _show('Миний бүртгэл', _Account(logic));

  static Future<void> emergencyButton() => _show('Яаралтай тусламжийн товч', const _Emergency());

  /// Staff: the sound of an urgent alert that arrives while the app is open.
  static Future<void> alertSound() => _show(
    'Яаралтай дохионы дуу',
    Obx(() {
      final SosPrefs prefs = Get.find<SosPrefs>();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _SoundPicker(prefs.alertSound.value, prefs.setAlertSound),
          const SizedBox(height: 8),
          const _Paragraphs(<String>[
            'Апп нээлттэй үед яаралтай дохио ирэхэд энэ дуу тоглож, утас чичирнэ. '
                'Апп хаалттай үед утасны мэдэгдлийн дуу тоглоно.',
          ]),
        ],
      );
    }),
  );

  /// Who a student can go to at their own school, where and when.
  static Future<void> schoolContacts(SettingsLogic logic) =>
      _show('Сургуульдаа хэнд хандах вэ?', _SchoolContacts(logic));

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
      // A long sheet scrolls inside this height instead of running up under the status bar.
      constraints: BoxConstraints(maxHeight: Get.height * 0.88),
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

/// Hold time, location and sound of the red button. Everything is saved on this phone at once.
class _Emergency extends StatelessWidget {
  const _Emergency();

  @override
  Widget build(BuildContext context) {
    final SosPrefs prefs = Get.find<SosPrefs>();
    return Obx(() {
      final int hold = prefs.holdSeconds.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const _Label('Дарах хугацаа'),
          for (final int s in SosPrefs.holdChoices) _Option(SosPrefs.holdLabel(s), s == hold, () => prefs.setHold(s)),
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 6),
            child: Text(
              hold == 0
                  ? 'Нэг товшиход дохио шууд илгээгдэнэ. Санамсаргүй дарахаас болгоомжлоорой.'
                  : 'Утас секунд тутам чичирч тоолно, эрт тавьбал цуцлагдана.',
              style: TextStyle(
                color: hold == 0 ? AppColors.sosText : AppColors.textMuted,
                fontSize: 12.5,
                height: 1.45,
              ),
            ),
          ),
          const Divider(height: 20, color: AppColors.border),
          // Own Material: the sheet's white box would hide the tile's ink.
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: prefs.sendLocation.value,
              onChanged: (bool on) async {
                final String? error = await prefs.setLocation(on);
                if (error != null) AppFeedback.error(error);
              },
              title: const Text('Байршлаа илгээх', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              subtitle: const Text(
                'Яаралтай дохиотой хамт таны одоогийн байршил (GPS) сургуульд очно.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12.5, height: 1.4),
              ),
            ),
          ),
          const Divider(height: 20, color: AppColors.border),
          const _Label('Дохио илгээгдэх үеийн дуу'),
          _SoundPicker(prefs.sentSound.value, prefs.setSentSound),
          const SizedBox(height: 8),
          const _Paragraphs(<String>[
            'Яаралтай дохио нэртэй илгээгдэнэ, ингэснээр сургууль тан руу хурдан хүрнэ.',
            'Амь насанд аюултай үед 102 (цагдаа) эсвэл 108 (хүүхдийн тусламжийн утас) руу шууд залгаарай. '
                'Эдгээр товч нэвтрээгүй, интернетгүй үед ч ажиллана.',
          ]),
        ],
      );
    });
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      text,
      style: const TextStyle(color: AppColors.textMuted, fontSize: 13, fontWeight: FontWeight.w700),
    ),
  );
}

/// One row of a single-choice list.
class _Option extends StatelessWidget {
  const _Option(this.label, this.selected, this.onTap);

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: <Widget>[
              Icon(
                selected ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded,
                color: selected ? AppColors.primary : AppColors.hint,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 15, fontWeight: selected ? FontWeight.w800 : FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Choosing a sound also plays it once.
class _SoundPicker extends StatelessWidget {
  const _SoundPicker(this.selected, this.onPick);

  final String selected;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      for (final MapEntry<String, String> s in SosPrefs.sounds.entries)
        _Option(s.value, s.key == selected, () => onPick(s.key)),
    ],
  );
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.onEdit});

  final String label;
  final String value;

  /// Shows a pencil: the user may change this field.
  final VoidCallback? onEdit;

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
          if (onEdit != null)
            Semantics(
              button: true,
              label: '$label засах',
              child: InkResponse(
                onTap: onEdit,
                radius: 24,
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.edit_outlined, size: 20, color: AppColors.primary),
                ),
              ),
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
          _Row('Нэр', user?.name ?? '—'),
          _Row('И-мэйл', field('login')),
          _Row('Үүрэг', user?.role.label ?? '—'),
          if (user?.role != UserRole.ministry) _Row('Сургууль', field('school')),
          if (student) _Row('Анги', field('className')),
          if (user?.role == UserRole.beg) _Row('Боловсролын газар', field('beg')),
          _Row(
            'Утас',
            field('phone'),
            onEdit: p == null
                ? null
                : () => _edit(logic, 'phone', 'Утасны дугаар', p['phone'] as String?, TextInputType.phone),
          ),
          _Row(
            'Холбоо барих и-мэйл',
            field('contactEmail'),
            onEdit: p == null
                ? null
                : () => _edit(
                    logic,
                    'contactEmail',
                    'Холбоо барих и-мэйл',
                    p['contactEmail'] as String?,
                    TextInputType.emailAddress,
                  ),
          ),
          if (student) ...<Widget>[
            const SizedBox(height: 8),
            const Text(
              'Нэр, анги, сургуулийн мэдээлэл сургуулийн бүртгэлээс автоматаар ирнэ. '
              'Профайл зураг, утас, холбоо барих и-мэйлээ өөрөө өөрчилж болно.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12.5, height: 1.45),
            ),
          ],
        ],
      );
    });
  }

  /// One-field editor for the phone number or the contact email. Stays open until the server accepts.
  static Future<void> _edit(SettingsLogic logic, String key, String title, String? current, TextInputType keyboard) {
    final TextEditingController text = TextEditingController(text: current ?? '');
    final RxnString error = RxnString();
    final RxBool busy = false.obs;
    Future<void> save() async {
      busy.value = true;
      error.value = await logic.saveContact(key, text.text);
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
          title: Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          content: TextField(
            controller: text,
            autofocus: true,
            keyboardType: keyboard,
            autocorrect: false,
            onSubmitted: (_) => save(),
            decoration: InputDecoration(errorText: error.value, errorMaxLines: 2, hintText: 'Хоосон орхиж болно'),
          ),
          actions: <Widget>[
            TextButton(onPressed: () => Get.back<void>(), child: const Text('Болих')),
            FilledButton(onPressed: busy.value ? null : save, child: const Text('Хадгалах')),
          ],
        ),
      ),
    );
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

/// One person a student can go to at school. The class teacher's [role] gets the student's class added.
typedef _Contact = ({
  IconData icon,
  Color color,
  String role,
  String name,
  String about,
  String where,
  String when,
  String phone,
});

// ponytail: example people, the same for every school. Real ones need a table per school and a
// screen where school staff keep it up to date.
const List<_Contact> _contacts = <_Contact>[
  (
    icon: Icons.school_outlined,
    color: Color(0xFF315FC7),
    role: 'Миний ангийн багш',
    name: 'Б. Наранцэцэг',
    about: 'Хичээлийн ачаалал, ангийн уур амьсгал, найз нөхдийн үл ойлголцол болон эхний ярилцлага.',
    where: '204 тоот · 2-р давхар (ангийн өрөө)',
    when: 'Даваа–Баасан · 08:30–17:00',
    phone: '9900-8811',
  ),
  (
    icon: Icons.volunteer_activism_outlined,
    color: Color(0xFF146C43),
    role: 'Нийгмийн ажилтан',
    name: 'Э. Оюунчимэг',
    about: 'Дээрэлхэлт, гэр бүлийн асуудал, хүүхдийн эрх, хамгааллын тусламж.',
    where: '105 тоот · 1-р давхар',
    when: 'Даваа–Баасан · 09:00–17:00',
    phone: '9900-8822',
  ),
  (
    icon: Icons.psychology_outlined,
    color: Color(0xFF6B66FF),
    role: 'Сургуулийн сэтгэл зүйч',
    name: 'Г. Болормаа',
    about: 'Сэтгэл санаа, түгшүүр, стресс, ганцаарчилсан зөвлөгөө. Яриа нууц хэвээр үлдэнэ.',
    where: '108 тоот · 1-р давхар (зөвлөгөөний өрөө)',
    when: 'Даваа, Лхагва, Баасан · 10:00–16:00',
    phone: '9900-8833',
  ),
];

class _SchoolContacts extends StatelessWidget {
  const _SchoolContacts(this.logic);

  final SettingsLogic logic;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final Map<String, dynamic>? p = logic.state.profile.value;
      final String missing = logic.state.profileLoading.value ? '…' : '—';
      final String className = (p?['className'] as String?) ?? missing;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'Өөрийн ангийн багш, нийгмийн ажилтан, сэтгэл зүйчийн уулзах өрөө ба цагийн мэдээлэл.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 14, height: 1.45),
          ),
          const SizedBox(height: 14),
          _Row('Сургууль', (p?['school'] as String?) ?? missing),
          _Row('Анги', className),
          const SizedBox(height: 8),
          for (final _Contact c in _contacts)
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: c.color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(c.icon, color: c.color, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              c == _contacts.first && p?['className'] != null ? '${c.role} · $className' : c.role,
                              style: TextStyle(color: c.color, fontSize: 13, fontWeight: FontWeight.w700),
                            ),
                            Text(c.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(c.about, style: const TextStyle(color: AppColors.textMuted, fontSize: 14, height: 1.45)),
                  const Divider(height: 22, color: AppColors.border),
                  _ContactLine(Icons.place_outlined, 'Хаана', c.where),
                  _ContactLine(Icons.schedule_rounded, 'Хэзээ', c.when),
                  _ContactLine(Icons.call_outlined, 'Ажлын утас', '${c.phone} (Жишээ)'),
                ],
              ),
            ),
          const SizedBox(height: 12),
          const Text(
            'Энд жишээ мэдээлэл харагдаж байна. Сургууль бүр өөрийн багш, ажилтны мэдээллийг оруулна.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12, height: 1.45),
          ),
        ],
      );
    });
  }
}

class _ContactLine extends StatelessWidget {
  const _ContactLine(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: <InlineSpan>[
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: value),
                ],
              ),
              style: const TextStyle(fontSize: 14, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
