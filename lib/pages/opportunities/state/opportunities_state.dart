import 'package:get/get.dart';

import '../../../app/model/opportunities.dart';
import '../../../app/model/support_content.dart';

class OpportunitiesState {
  final Rxn<Opportunities> data = Rxn<Opportunities>();
  final Rxn<SupportContent> support = Rxn<SupportContent>();
  final RxBool failed = false.obs;

  /// Selected chip on the places screen; 'all' shows every place.
  final RxString placeCategory = 'all'.obs;
}
