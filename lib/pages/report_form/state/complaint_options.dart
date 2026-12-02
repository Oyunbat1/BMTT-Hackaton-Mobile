import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widget/hearme_art.dart';

/// One card of "Гомдлын төрөл" from the prototype.
///
/// The database only accepts physical / verbal / cyber / sexual / social / other
/// (CHECK on SOS_REPORT.CATEGORY), so each card maps onto the closest value. The last two cards
/// both land in `other` until the DBA adds categories; staff then see "Бусад" for both.
class ComplaintCategory {
  const ComplaintCategory({
    required this.id,
    required this.title,
    required this.hint,
    required this.apiValue,
    required this.surface,
    required this.titleColor,
    required this.bodyColor,
    required this.halo,
    required this.mood,
  });

  final String id;
  final String title;
  final String hint;
  final String apiValue;
  final Color surface;
  final Color titleColor;
  final Color bodyColor;
  final Color halo;
  final Mascot mood;
}

const List<ComplaintCategory> complaintCategories = <ComplaintCategory>[
  ComplaintCategory(
    id: 'bullying',
    title: 'Дээрэлхэлт, дарамт',
    hint: 'Шоглох, гадуурхах, цахим болон үг хэллэгээр дарамтлах',
    apiValue: 'verbal',
    surface: AppColors.helpSurface,
    titleColor: AppColors.helpTitle,
    bodyColor: AppColors.helpBody,
    halo: Color(0xFF1B4CC4),
    mood: Mascot.concerned,
  ),
  ComplaintCategory(
    id: 'violence',
    title: 'Хүчирхийлэл, заналхийлэл',
    hint: 'Цохих, гэмтээх, айлган сүрдүүлэх эсвэл аюул учруулах',
    apiValue: 'physical',
    surface: AppColors.complaintSurface,
    titleColor: AppColors.complaintTitle,
    bodyColor: AppColors.complaintBody,
    halo: Color(0xFFD99B00),
    mood: Mascot.concerned,
  ),
  ComplaintCategory(
    id: 'discrimination',
    title: 'Зүй бус харилцаа, ялгаварлан гадуурхалт',
    hint: 'Шударга бус харьцах, доромжлох, ялгаварлан гадуурхах',
    apiValue: 'social',
    surface: Color(0xFFF9D8D4),
    titleColor: Color(0xFF5C1A14),
    bodyColor: Color(0xFF7A2E27),
    halo: AppColors.sos,
    mood: Mascot.concerned,
  ),
  ComplaintCategory(
    id: 'environment',
    title: 'Сургуулийн орчны аюулгүй байдал',
    hint: 'Харанхуй хэсэг, эвдэрсэн шат, хаалга, ангийн аюултай нөхцөл',
    apiValue: 'other',
    surface: Color(0xFFD9F1E3),
    titleColor: Color(0xFF0C3B26),
    bodyColor: Color(0xFF1F5C3F),
    halo: Color(0xFF1F8A5B),
    mood: Mascot.concerned,
  ),
  ComplaintCategory(
    id: 'other',
    title: 'Бусад',
    hint: 'Дээрхэд багтаагүй сургуультай холбоотой бусад асуудал',
    apiValue: 'other',
    surface: AppColors.staffSurface,
    titleColor: AppColors.staffTitle,
    bodyColor: Color(0xFF4A3A86),
    halo: Color(0xFF5B3CC4),
    mood: Mascot.happy,
  ),
];

/// Who receives the report first. Choosing BEG or Ministry skips the levels below it, which is
/// the way out when a child does not trust the school. The server enforces the visibility.
enum ReportTarget {
  school('SCHOOL', 'Сургууль', 'Сургуулийн захиргаа хүлээн авна', Icons.school_outlined),
  beg(
    'BEG',
    'Боловсролын газар',
    'Сургуульд харагдахгүй, шууд Боловсролын газарт очно',
    Icons.account_balance_outlined,
  ),
  ministry('MINISTRY', 'Яам', 'Сургууль, Боловсролын газарт харагдахгүй, шууд Яаманд очно', Icons.apartment_outlined);

  const ReportTarget(this.apiValue, this.title, this.hint, this.icon);

  final String apiValue;
  final String title;
  final String hint;
  final IconData icon;
}
