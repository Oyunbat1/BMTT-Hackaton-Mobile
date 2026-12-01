import 'package:flutter/material.dart';

import '../../../app/model/user_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/action_card.dart';
import '../../../app/widget/hearme_art.dart';
import '../../../app/widget/home_header.dart';
import '../suite/staff_home_pages.dart';

class StaffHomeTab extends StatelessWidget {
  const StaffHomeTab({super.key, required this.user});

  final AppUser? user;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: <Widget>[
        HomeHeader(
          name: user?.name ?? '',
          subtitle: user?.role.label,
          onNotifications: StaffHomePages.openNotifications,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                margin: EdgeInsets.zero,
                color: Colors.white,
                elevation: 0.5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                child: const ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: Icon(Icons.checklist_rounded, color: AppColors.primary),
                  title: Text('Миний хийх ажлууд', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5)),
                  trailing: Icon(Icons.chevron_right_rounded, color: AppColors.hint),
                  onTap: StaffHomePages.openTasks,
                ),
              ),
              const SizedBox(height: 18),
              const Text('Ирсэн хүсэлтүүд',
                  style: TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w800, fontSize: 13)),
              const SizedBox(height: 10),
              const ActionCard(
                title: 'Гомдлын хүсэлтүүд',
                surface: AppColors.staffSurface,
                titleColor: AppColors.staffTitle,
                arrowColor: AppColors.staffArrow,
                mood: Mascot.concerned,
                halo: Color(0xFF5B3CC4),
                onTap: StaffHomePages.openComplaints,
              ),
              const SizedBox(height: 14),
              const ActionCard(
                title: 'Тусламжийн хүсэлтүүд',
                surface: Color(0xFFD3E0FC),
                titleColor: AppColors.helpTitle,
                arrowColor: AppColors.primary,
                mood: Mascot.happy,
                halo: Color(0xFF1B4CC4),
                onTap: StaffHomePages.openHelpRequests,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
