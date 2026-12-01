import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widget/action_card.dart';
import '../../../app/widget/hearme_art.dart';
import '../../../app/widget/home_header.dart';
import '../suite/student_home_pages.dart';

class StudentHomeTab extends StatelessWidget {
  const StudentHomeTab({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: <Widget>[
        HomeHeader(name: name, onNotifications: StudentHomePages.openNotifications),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const ActionCard(
                title: 'Тусламж хүсэх',
                description: 'Хэн нэгэнтэй ярилцах, зөвлөгөө эсвэл дэмжлэг авах',
                surface: AppColors.helpSurface,
                titleColor: AppColors.helpTitle,
                descriptionColor: AppColors.helpBody,
                arrowColor: AppColors.primary,
                mood: Mascot.happy,
                halo: Color(0xFF1B4CC4),
                onTap: StudentHomePages.openHelp,
              ),
              const SizedBox(height: 14),
              const ActionCard(
                title: 'Гомдол гаргах',
                description: 'Сургууль дээр болсон асуудлыг мэдэгдэж, шалгуулах',
                surface: AppColors.complaintSurface,
                titleColor: AppColors.complaintTitle,
                descriptionColor: AppColors.complaintBody,
                arrowColor: AppColors.complaintArrow,
                mood: Mascot.concerned,
                halo: Color(0xFFD99B00),
                onTap: StudentHomePages.openComplaint,
              ),
              const SizedBox(height: 14),
              _PillButton(
                icon: Icons.help_outline_rounded,
                label: 'Алийг сонгохоо мэдэхгүй байна',
                onTap: StudentHomePages.openNotSure,
              ),
              const SizedBox(height: 10),
              _PillButton(icon: Icons.menu_book_outlined, label: 'Аппын заавар', onTap: StudentHomePages.openGuide),
            ],
          ),
        ),
      ],
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label, textAlign: TextAlign.center),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(46),
        backgroundColor: Colors.white,
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.border),
        textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}
