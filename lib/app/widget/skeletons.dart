import 'package:flutter/material.dart';

import 'shimmer_box.dart';

/// Loading shape of one list row: a white card with a short line, a title and two chips.
class SkeletonTile extends StatelessWidget {
  const SkeletonTile({super.key, this.titleWidth = 180});

  final double titleWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9ECF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const ShimmerBox(width: 150, height: 12, radius: 6, soft: true),
          const SizedBox(height: 10),
          ShimmerBox(width: titleWidth, height: 18, radius: 8),
          const SizedBox(height: 8),
          const ShimmerBox(width: 230, height: 12, radius: 6, soft: true),
          const SizedBox(height: 14),
          const Row(
            children: <Widget>[
              ShimmerBox(width: 78, height: 22, radius: 11, soft: true),
              SizedBox(width: 8),
              ShimmerBox(width: 110, height: 22, radius: 11, soft: true),
            ],
          ),
        ],
      ),
    );
  }
}

/// A few [SkeletonTile]s, read by screen readers as one "loading" message.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 4, this.label = 'Ачаалж байна'});

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: Column(children: <Widget>[for (int i = 0; i < count; i++) SkeletonTile(titleWidth: i.isEven ? 180 : 140)]),
    );
  }
}

/// Loading shape of a report's detail screen: the summary card, the text card and the timeline card.
class SkeletonDetail extends StatelessWidget {
  const SkeletonDetail({super.key});

  static Widget _panel(List<Widget> children) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFE9ECF2)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Хүсэлт ачаалж байна',
      child: Column(
        children: <Widget>[
          _panel(const <Widget>[
            ShimmerBox(width: 110, height: 12, radius: 6, soft: true),
            SizedBox(height: 8),
            ShimmerBox(width: 190, height: 26),
            SizedBox(height: 14),
            Row(
              children: <Widget>[
                ShimmerBox(width: 90, height: 22, radius: 11, soft: true),
                SizedBox(width: 8),
                ShimmerBox(width: 120, height: 22, radius: 11, soft: true),
              ],
            ),
            SizedBox(height: 14),
            ShimmerBox(height: 14, radius: 7, soft: true),
            SizedBox(height: 10),
            ShimmerBox(height: 14, radius: 7, soft: true),
            SizedBox(height: 10),
            ShimmerBox(width: 200, height: 14, radius: 7, soft: true),
          ]),
          _panel(const <Widget>[
            ShimmerBox(width: 120, height: 16, radius: 8),
            SizedBox(height: 12),
            ShimmerBox(height: 14, radius: 7, soft: true),
            SizedBox(height: 8),
            ShimmerBox(width: 240, height: 14, radius: 7, soft: true),
          ]),
          _panel(const <Widget>[
            ShimmerBox(width: 60, height: 16, radius: 8),
            SizedBox(height: 12),
            ShimmerBox(width: 200, height: 14, radius: 7, soft: true),
            SizedBox(height: 10),
            ShimmerBox(width: 170, height: 14, radius: 7, soft: true),
          ]),
        ],
      ),
    );
  }
}
