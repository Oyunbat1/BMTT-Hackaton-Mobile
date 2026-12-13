import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/model/user_model.dart';
import '../../../app/theme/app_theme.dart';

/// Bottom sheets opened from the Settings tiles.
abstract class SettingsSheets {
  static Future<void> account(AppUser? user, Future<Map<String, dynamic>?> profile) => _show(
    'Миний бүртгэл',
    FutureBuilder<Map<String, dynamic>?>(
      future: profile,
      builder: (BuildContext context, AsyncSnapshot<Map<String, dynamic>?> snap) {
        final Map<String, dynamic>? p = snap.data;
        final String loading = snap.connectionState == ConnectionState.waiting ? '…' : '—';
        String field(String key) => (p?[key] as String?) ?? loading;
        return Column(
          children: <Widget>[
            _Row('Нэр', user?.name ?? '—'),
            _Row('И-мэйл', field('login')),
            _Row('Үүрэг', user?.role.label ?? '—'),
            if (user?.role != UserRole.ministry) _Row('Сургууль', field('school')),
            if (user?.isStudent ?? false) _Row('Анги', field('className')),
            if (user?.role == UserRole.beg) _Row('Боловсролын газар', field('beg')),
          ],
        );
      },
    ),
  );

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
    SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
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
