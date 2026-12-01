import '../../../app/model/report_model.dart';

/// Groups smaller than this are hidden so a single child can't be recognised from the summary.
const int minGroupSize = 3;

class RecurringIssues {
  const RecurringIssues(this.groups, this.hiddenGroups);

  /// Largest first.
  final List<MapEntry<String, int>> groups;
  final int hiddenGroups;

  static RecurringIssues from(Iterable<Report> reports, String Function(Report) keyOf) {
    final Map<String, int> counts = <String, int>{};
    for (final Report r in reports) {
      counts.update(keyOf(r), (int n) => n + 1, ifAbsent: () => 1);
    }
    final List<MapEntry<String, int>> shown = counts.entries
        .where((MapEntry<String, int> e) => e.value >= minGroupSize)
        .toList()
      ..sort((MapEntry<String, int> a, MapEntry<String, int> b) => b.value.compareTo(a.value));
    return RecurringIssues(shown, counts.length - shown.length);
  }
}
