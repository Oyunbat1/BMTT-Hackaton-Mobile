import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:record/record.dart';

import '../../../app/model/report_model.dart';
import '../../../app/service/api_client.dart';
import '../../../app/service/report_service.dart';
import '../state/complaint_options.dart';
import '../state/report_form_state.dart';

class ReportFormLogic extends GetxController {
  /// The server rejects descriptions shorter than this.
  static const int minDescription = 5;
  static const int maxDescription = 5000;

  final ReportFormState state = ReportFormState();
  final ReportService _reports = Get.find<ReportService>();
  final TextEditingController description = TextEditingController();

  /// The server takes 6 files per report, each under 4 MB.
  static const int maxAttachments = 6;
  static const int maxBytes = 4 * 1024 * 1024;

  /// 3 minutes of 64 kbps AAC is about 1.5 MB.
  static const int maxRecordSeconds = 180;

  final AudioRecorder _recorder = AudioRecorder();
  Timer? _recordTimer;

  @override
  void onInit() {
    super.onInit();
    // Text handed over by "Асуудлаа шууд бичих", so the child does not type it twice.
    final Object? args = Get.arguments;
    if (args is Map && args['description'] is String) {
      description.text = args['description'] as String;
      state.descriptionLength.value = description.text.trim().length;
    }
    _loadPhone();
    description.addListener(() {
      state.descriptionLength.value = description.text.trim().length;
      state.error.value = null;
    });
  }

  @override
  void onClose() {
    _recordTimer?.cancel();
    _recorder.dispose();
    description.dispose();
    super.onClose();
  }

  void selectCategory(ComplaintCategory category) {
    state.category.value = category;
    state.error.value = null;
  }

  void selectTarget(ReportTarget target) => state.target.value = target;

  void setCriminal(bool value) => state.isCriminal.value = value;

  void setAnonymous(bool value) => state.isAnonymous.value = value;

  void setAllowContact(bool value) => state.allowContact.value = value;

  /// Saves the student's phone number to their account from this form. Returns an error to show, or null.
  Future<String?> savePhone(String value) async {
    final String v = value.trim();
    if (!RegExp(r'^\+?\d{8,15}$').hasMatch(v)) return 'Утасны дугаараа зөв оруулна уу (8 орон)';
    try {
      await Get.find<ApiClient>().patch('/me', <String, dynamic>{'phone': v});
    } on ApiException catch (e) {
      return e.message;
    }
    state.phone.value = v;
    state.allowContact.value = true;
    return null;
  }

  Future<void> _loadPhone() async {
    try {
      final Map<String, dynamic> data = await Get.find<ApiClient>().get('/me');
      state.phone.value = (data['profile'] as Map<String, dynamic>?)?['phone'] as String?;
    } on ApiException {
      // Offline: the checkbox stays off, the report can still be sent.
    }
  }

  bool get canAttach => state.attachments.length < maxAttachments;

  Future<void> addPhoto(ImageSource source) async {
    if (!canAttach) return _tooMany();
    try {
      final XFile? file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (file == null) return;
      final Uint8List bytes = await file.readAsBytes();
      if (bytes.length > maxBytes) {
        state.error.value = 'Зураг хэт том байна (4 MB хүртэл)';
        return;
      }
      state.attachments.add(DraftAttachment.image(bytes));
      state.error.value = null;
    } on Exception {
      state.error.value = source == ImageSource.camera
          ? 'Камер нээгдсэнгүй. Утасныхаа тохиргооноос зөвшөөрөл өгнө үү.'
          : 'Зургийн сан нээгдсэнгүй. Утасныхаа тохиргооноос зөвшөөрөл өгнө үү.';
    }
  }

  Future<void> toggleRecording() => state.isRecording.value ? stopRecording() : _startRecording();

  Future<void> _startRecording() async {
    if (!canAttach) return _tooMany();
    if (!await _recorder.hasPermission()) {
      state.error.value = 'Дуу бичихийн тулд утасныхаа тохиргооноос микрофоны зөвшөөрөл өгнө үү.';
      return;
    }
    final String path = '${Directory.systemTemp.path}/heybro_${DateTime.now().millisecondsSinceEpoch}.m4a';
    // Show the recording bar at once: the recorder itself can take a second to start.
    state.error.value = null;
    state.recordSeconds.value = 0;
    state.isRecording.value = true;
    try {
      await _recorder.start(const RecordConfig(bitRate: 64000, numChannels: 1), path: path);
    } on Exception {
      state.isRecording.value = false;
      state.error.value = 'Дуу бичиж эхэлж чадсангүй. Дахин оролдоно уу.';
      return;
    }
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      state.recordSeconds.value++;
      if (state.recordSeconds.value >= maxRecordSeconds) stopRecording();
    });
  }

  Future<void> stopRecording() async {
    if (!state.isRecording.value) return;
    _recordTimer?.cancel();
    state.isRecording.value = false;
    final String? path = await _recorder.stop();
    if (path == null || state.recordSeconds.value < 1) return; // a slip of the finger
    final Uint8List bytes = await File(path).readAsBytes();
    state.attachments.add(DraftAttachment.audio(bytes, path, Duration(seconds: state.recordSeconds.value)));
  }

  void removeAttachment(DraftAttachment a) => state.attachments.remove(a);

  void _tooMany() => state.error.value = '$maxAttachments хүртэл файл хавсаргана';

  /// Says what is missing instead of silently disabling the button.
  String? get missing {
    if (state.category.value == null) return 'Гомдлын төрлөө сонгоно уу';
    if (state.descriptionLength.value < minDescription) {
      return 'Юу болсныг дор хаяж $minDescription тэмдэгтээр бичнэ үү';
    }
    return null;
  }

  Future<void> submit() async {
    if (state.isSubmitting.value) return;
    final String? problem = missing;
    if (problem != null) {
      state.error.value = problem;
      return;
    }
    await stopRecording();
    state.isSubmitting.value = true;
    state.error.value = null;
    try {
      final CreatedReport created = await _reports.create(
        category: state.category.value!.apiValue,
        severity: state.isCriminal.value ? 'high' : 'medium',
        description: description.text.trim(),
        targetLevel: state.target.value.apiValue,
        isAnonymous: state.isAnonymous.value,
        allowContact: !state.isAnonymous.value && state.phone.value != null && state.allowContact.value,
      );
      // The report is already saved; a file that fails is counted and shown, not retried.
      int failed = 0;
      for (final DraftAttachment a in state.attachments) {
        try {
          await _reports.uploadAttachment(created.id, a.bytes, a.contentType);
        } on ApiException {
          failed++;
        }
      }
      state.failedUploads.value = failed;
      state.sent.value = created;
    } on ApiException catch (e) {
      state.error.value = e.message;
    } finally {
      state.isSubmitting.value = false;
    }
  }
}
