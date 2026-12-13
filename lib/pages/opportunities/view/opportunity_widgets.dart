import 'package:flutter/material.dart';

import '../../../app/widget/home_card.dart';
import '../../../app/widget/status_chip.dart';
import '../suite/opportunities_pages.dart';

const Color oppInk = Color(0xFF0B1736);
const Color oppBlue = Color(0xFF2563EB);
const Color oppLine = Color(0xFFDCE7F9);
const Color oppMuted = Color(0xFF4B5F88);
const Color oppGold = Color(0xFF8D6200);

/// A Боломж sub-screen: back button, title, one line under it, then [children].
class OppSubPage extends StatelessWidget {
  const OppSubPage({super.key, required this.title, required this.subtitle, required this.children});

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HomeBackdrop(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'Боломж руу буцах',
                  onPressed: OpportunitiesPages.close,
                  icon: const Icon(Icons.arrow_back_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: oppLine),
                    fixedSize: const Size(44, 44),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: const TextStyle(color: homeTitleColor, fontSize: 24, fontWeight: FontWeight.w800, height: 1.2),
                ),
              ),
              const SizedBox(height: 6),
              Text(subtitle, style: const TextStyle(color: homeBodyColor, fontSize: 14, height: 1.45)),
              const SizedBox(height: 18),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class OppSectionTitle extends StatelessWidget {
  const OppSectionTitle(this.text, {super.key, this.top = 8});

  final String text;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 10),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: const TextStyle(color: oppMuted, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 0.2),
        ),
      ),
    );
  }
}

/// One small icon + text line on a card.
class OppMeta extends StatelessWidget {
  const OppMeta(this.icon, this.text, {super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 15, color: oppMuted),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text, style: const TextStyle(color: Color(0xFF425884), fontSize: 12.5, height: 1.35)),
          ),
        ],
      ),
    );
  }
}

/// A white list card: a coloured kicker, a bold title, a short line and meta rows. Tapping opens details.
class OppCard extends StatelessWidget {
  const OppCard({
    super.key,
    required this.kicker,
    required this.title,
    required this.onTap,
    this.body,
    this.meta = const <Widget>[],
    this.kickerColor = oppBlue,
    this.badge,
    this.badgeFree,
  });

  final String kicker;
  final String title;
  final String? body;
  final List<Widget> meta;
  final Color kickerColor;
  final String? badge;

  /// Colours [badge] green (free) or amber (paid); null keeps it blue.
  final bool? badgeFree;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: Color(0xFFE2ECFA)),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        kicker,
                        style: TextStyle(color: kickerColor, fontSize: 12, fontWeight: FontWeight.w800),
                      ),
                    ),
                    if (badge != null) OppBadge(badge!, free: badgeFree),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  title,
                  style: const TextStyle(color: oppInk, fontSize: 16, fontWeight: FontWeight.w800, height: 1.3),
                ),
                if (body != null) ...<Widget>[
                  const SizedBox(height: 6),
                  Text(
                    body!,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFF425884), fontSize: 13.5, height: 1.45),
                  ),
                ],
                ...meta,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OppBadge extends StatelessWidget {
  const OppBadge(this.text, {super.key, this.free});

  final String text;

  /// Green with a crossed-out coin for free, amber with a banknote for paid, plain blue when not
  /// about money. The icon repeats the colour's meaning for people who cannot tell them apart.
  final bool? free;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, IconData? icon) = switch (free) {
      true => (const Color(0xFFE7F8EF), const Color(0xFF0F7A45), Icons.money_off_rounded),
      false => (const Color(0xFFFFF4DB), oppGold, Icons.payments_rounded),
      null => (const Color(0xFFEAF1FF), oppBlue, null),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: chipLabel(text, fg, icon, FontWeight.w800),
    );
  }
}

typedef OppDetailList = ({String title, List<String> items, bool numbered});

/// Opens a scrollable bottom sheet with the full details of a place, event, program and so on.
/// Phone numbers and e-mails in the sample data are shown as plain text on purpose: they are examples.
void showOppDetails(
  BuildContext context, {
  required String kicker,
  required String title,
  String? summary,
  List<Widget> badges = const <Widget>[],
  List<(String, String)> rows = const <(String, String)>[],
  List<OppDetailList> lists = const <OppDetailList>[],
  String? note,
  String? noteTitle,
}) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (BuildContext context) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (BuildContext context, ScrollController scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: <Widget>[
          Text(
            kicker,
            style: const TextStyle(color: oppBlue, fontSize: 12.5, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Semantics(
            header: true,
            child: Text(
              title,
              style: const TextStyle(color: oppInk, fontSize: 20, fontWeight: FontWeight.w800, height: 1.3),
            ),
          ),
          if (badges.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: badges),
          ],
          if (summary != null) ...<Widget>[
            const SizedBox(height: 12),
            Text(summary, style: const TextStyle(color: Color(0xFF425884), fontSize: 14, height: 1.55)),
          ],
          if (rows.isNotEmpty) ...<Widget>[
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F8FF),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: oppLine),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  for (int i = 0; i < rows.length; i++) ...<Widget>[
                    if (i > 0) const Divider(height: 1, color: Color(0xFFE2ECFA)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            rows[i].$1,
                            style: const TextStyle(color: Color(0xFF5A6B8C), fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            rows[i].$2,
                            style: const TextStyle(
                              color: oppInk,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          for (final OppDetailList l in lists)
            if (l.items.isNotEmpty) ...<Widget>[
              const SizedBox(height: 18),
              Text(
                l.title,
                style: const TextStyle(color: oppInk, fontSize: 15, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              for (int i = 0; i < l.items.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      // Text that numbers its own steps ("1. …", articles) reads as prose: no extra marker.
                      if (!l.items.any(_selfNumbered))
                        SizedBox(
                          width: 24,
                          child: Text(
                            l.numbered ? '${i + 1}.' : '•',
                            style: const TextStyle(color: oppBlue, fontSize: 14, fontWeight: FontWeight.w800),
                          ),
                        ),
                      Expanded(
                        child: Text(
                          l.items[i],
                          style: const TextStyle(color: Color(0xFF2B3B5E), fontSize: 14, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          if (note != null) ...<Widget>[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E8),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF5DFA8)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    noteTitle ?? 'Холбоо барих',
                    style: const TextStyle(color: oppGold, fontSize: 12.5, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(note, style: const TextStyle(color: oppInk, fontSize: 13.5, height: 1.45)),
                ],
              ),
            ),
          ],
        ],
      ),
    ),
  );
}

class OppEmpty extends StatelessWidget {
  const OppEmpty(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: homeBodyColor, fontSize: 14),
      ),
    );
  }
}

bool _selfNumbered(String item) => RegExp(r'^\d+[.)]\s').hasMatch(item);
