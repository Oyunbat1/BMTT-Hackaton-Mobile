import 'package:get/get.dart';

import '../../../app/model/opportunities.dart';
import '../../../app/model/support_content.dart';
import '../../../app/model/user_model.dart';
import '../../../app/service/auth_service.dart';
import '../state/opportunities_state.dart';

/// The "Боломж" tab: tips and exercises, places, psychologists' advice, volunteering, programs and the
/// quiz. Everything comes from bundled sample data, so it works offline and nothing is sent.
class OpportunitiesLogic extends GetxController {
  final OpportunitiesState state = OpportunitiesState();

  bool get isTeacher => Get.find<AuthService>().user.value?.role != UserRole.student;
  String get role => isTeacher ? 'teacher' : 'student';

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    state.failed.value = false;
    try {
      final (Opportunities o, SupportContent s) = await (Opportunities.load(), SupportContent.load()).wait;
      state.data.value = o;
      state.support.value = s;
    } catch (_) {
      state.failed.value = true;
    }
  }

  bool _serves(String audience) => audience == 'both' || audience == role;

  List<SupportVideo> get videos =>
      (state.support.value?.videos ?? <SupportVideo>[]).where((SupportVideo v) => _serves(v.targetRole)).toList();

  List<Exercise> get exercises => state.data.value?.exercisesFor(role) ?? <Exercise>[];

  List<Psychologist> get psychologists =>
      (state.support.value?.psychologists ?? <Psychologist>[]).where((Psychologist p) => p.servesRole(role)).toList();

  List<Volunteering> get volunteering => state.data.value?.volunteering ?? <Volunteering>[];

  List<Program> get programs => state.data.value?.programsFor(role) ?? <Program>[];

  List<({String id, String label})> get placeCategories => state.data.value?.placeCategories ?? const [];

  List<Place> get places {
    final String c = state.placeCategory.value;
    return (state.data.value?.placesFor(role) ?? <Place>[]).where((Place p) => c == 'all' || p.category == c).toList();
  }

  /// Events from today on, soonest first.
  List<LocalEvent> upcomingEvents([DateTime? now]) {
    final DateTime t = now ?? DateTime.now();
    final DateTime today = DateTime(t.year, t.month, t.day);
    return (state.data.value?.events ?? <LocalEvent>[]).where((LocalEvent e) => !e.date.isBefore(today)).toList()
      ..sort((LocalEvent a, LocalEvent b) => a.date.compareTo(b.date));
  }

  void pickPlaceCategory(String id) => state.placeCategory.value = id;
}
