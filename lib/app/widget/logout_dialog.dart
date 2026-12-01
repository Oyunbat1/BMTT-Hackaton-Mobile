import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

Future<bool> confirmLogout(BuildContext context) async {
  final bool? yes = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialog) => AlertDialog(
      backgroundColor: Colors.white,
      title: const Text('Системээс гарах уу?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      content: const Text('Гарахыг баталгаажуулбал одоогийн нэвтрэлтийн сесс дуусаж, нэвтрэх дэлгэц рүү буцна.'),
      actions: <Widget>[
        TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Буцах')),
        TextButton(
          onPressed: () => Navigator.pop(dialog, true),
          style: TextButton.styleFrom(backgroundColor: AppColors.sos, foregroundColor: Colors.white),
          child: const Text('Гарах'),
        ),
      ],
    ),
  );
  return yes == true;
}
