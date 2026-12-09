import 'package:get/get.dart';

import '../../../app/model/opportunities.dart';
import '../../../app/routes/app_routes.dart';
import '../view/exercise_view.dart';
import '../view/opportunity_sections.dart';

class OpportunitiesPages {
  static void openTips() => Get.to<void>(() => const TipsPage());
  static void openPlaces() => Get.to<void>(() => const PlacesPage());
  static void openAdvice() => Get.to<void>(() => const AdvicePage());
  static void openVolunteering() => Get.to<void>(() => const VolunteeringPage());
  static void openPrograms() => Get.to<void>(() => const ProgramsPage());
  static void openQuiz() => Get.toNamed<void>(Routes.attitudeQuiz);
  static void openExercise(Exercise e) => Get.to<void>(() => ExerciseView(exercise: e));
  static void close() => Get.back<void>();
}
