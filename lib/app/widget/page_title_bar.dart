import 'package:flutter/material.dart';

import 'notification_button.dart';

class PageTitleBar extends StatelessWidget {
  const PageTitleBar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        ),
        const NotificationButton(),
      ],
    );
  }
}

/// A tab that only has its title for now.
class PlaceholderTab extends StatelessWidget {
  const PlaceholderTab({super.key, required this.title, this.message});

  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            PageTitleBar(title: title),
            if (message != null)
              Expanded(
                child: Center(child: Text(message!, textAlign: TextAlign.center)),
              ),
          ],
        ),
      ),
    );
  }
}
