import 'dart:typed_data';

import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import 'complaint_options.dart';

class ReportFormState {
  final Rxn<ComplaintCategory> category = Rxn<ComplaintCategory>();
  final RxInt descriptionLength = 0.obs;
  final RxBool isCriminal = false.obs;

  /// On by default: a child should have to choose to give their name.
  final RxBool isAnonymous = true.obs;

  /// "Надтай эргэн холбогдож болно": staff see [phone] only when this is on and the name is not hidden.
  final RxBool allowContact = true.obs;

  /// The student's number from Settings; null when not set or offline.
  final RxnString phone = RxnString();
  final Rx<ReportTarget> target = ReportTarget.school.obs;

  /// Photos and voice recordings, uploaded one by one after the report is created.
  final RxList<DraftAttachment> attachments = <DraftAttachment>[].obs;
  final RxBool isRecording = false.obs;
  final RxInt recordSeconds = 0.obs;

  /// How many attachments did not reach the server (the report itself was still sent).
  final RxInt failedUploads = 0.obs;

  final RxBool isSubmitting = false.obs;
  final RxnString error = RxnString();

  /// Set once the server accepted the report; the page then shows the confirmation.
  final Rxn<CreatedReport> sent = Rxn<CreatedReport>();
}

/// A photo or voice recording picked on the form, not yet uploaded.
class DraftAttachment {
  const DraftAttachment.image(this.bytes) : isAudio = false, path = null, duration = Duration.zero;
  const DraftAttachment.audio(this.bytes, String this.path, this.duration) : isAudio = true;

  final Uint8List bytes;
  final bool isAudio;

  /// The recorded .m4a file, so it can be played back before sending.
  final String? path;
  final Duration duration;

  String get contentType => isAudio ? 'audio/mp4' : (bytes.isNotEmpty && bytes[0] == 0x89 ? 'image/png' : 'image/jpeg');
}
