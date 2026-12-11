import 'package:flutter/material.dart';

import '../../../app/widget/hearme_art.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            BrandLogo(size: 84),
            SizedBox(height: 16),
            Text('HeyBro!', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
            SizedBox(height: 24),
            CircularProgressIndicator(semanticsLabel: 'Ачаалж байна'),
          ],
        ),
      ),
    );
  }
}
