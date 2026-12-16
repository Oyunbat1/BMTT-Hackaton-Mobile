import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_config.dart';
import '../model/report_model.dart';
import '../service/api_client.dart';
import '../theme/app_theme.dart';

/// Photos as a row of thumbnails (tap to open full screen), then one player per voice recording.
class AttachmentGallery extends StatelessWidget {
  const AttachmentGallery(this.attachments, {super.key});

  final List<ReportAttachment> attachments;

  @override
  Widget build(BuildContext context) {
    final List<ReportAttachment> images = attachments.where((ReportAttachment a) => a.isImage).toList();
    final List<ReportAttachment> audio = attachments.where((ReportAttachment a) => a.isAudio).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (images.isNotEmpty)
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              for (int i = 0; i < images.length; i++)
                PhotoThumb(
                  image: NetworkImage(_url(images[i]), headers: Get.find<ApiClient>().authHeaders),
                  label: 'Зураг ${i + 1}',
                ),
            ],
          ),
        if (images.isNotEmpty && audio.isNotEmpty) const SizedBox(height: 12),
        for (int i = 0; i < audio.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
            child: AudioTile(url: _url(audio[i]), label: 'Дуу бичлэг ${i + 1}'),
          ),
      ],
    );
  }

  static String _url(ReportAttachment a) => a.url.startsWith('http') ? a.url : '${AppConfig.apiUrl}${a.url}';
}

/// A square photo. Tapping opens it full screen with pinch-to-zoom; [onRemove] adds an × button.
class PhotoThumb extends StatelessWidget {
  const PhotoThumb({super.key, required this.image, required this.label, this.onRemove, this.size = 84});

  final ImageProvider image;
  final String label;
  final VoidCallback? onRemove;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Semantics(
          button: true,
          label: '$label, томруулж харах',
          child: GestureDetector(
            onTap: () => _open(),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: DarkMode.photo(
                Image(
                  image: image,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => Container(
                    width: size,
                    height: size,
                    color: AppColors.background,
                    child: const Icon(Icons.broken_image_outlined, color: AppColors.textMuted),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (onRemove != null)
          Positioned(
            top: -8,
            right: -8,
            child: Semantics(
              button: true,
              label: '$label устгах',
              excludeSemantics: true,
              child: GestureDetector(
                onTap: onRemove,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.text,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(Icons.close_rounded, color: Colors.white, size: 16),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _open() => Get.dialog<void>(
    Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: DarkMode.photo(
        Stack(
          children: <Widget>[
            Positioned.fill(
              child: InteractiveViewer(
                maxScale: 5,
                child: Image(image: image, fit: BoxFit.contain),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: IconButton(
                  tooltip: 'Хаах',
                  onPressed: Get.back<void>,
                  icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
                  style: IconButton.styleFrom(backgroundColor: Colors.white24),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    useSafeArea: false,
    barrierColor: Colors.black,
  );
}

/// Play/pause for one voice recording, with a progress bar and time. Plays a local file
/// ([path]) or downloads a protected one ([url]) the first time play is pressed.
class AudioTile extends StatefulWidget {
  const AudioTile({super.key, this.path, this.url, required this.label, this.onRemove});

  final String? path;
  final String? url;
  final String label;
  final VoidCallback? onRemove;

  @override
  State<AudioTile> createState() => _AudioTileState();
}

class _AudioTileState extends State<AudioTile> {
  final AudioPlayer _player = AudioPlayer();
  PlayerState _state = PlayerState.stopped;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  String? _file;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _file = widget.path;
    _player.onPlayerStateChanged.listen((PlayerState s) {
      if (mounted) setState(() => _state = s);
    });
    _player.onPositionChanged.listen((Duration p) {
      if (mounted) setState(() => _position = p);
    });
    _player.onDurationChanged.listen((Duration d) {
      if (mounted) setState(() => _duration = d);
    });
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _position = Duration.zero);
    });
    if (_file != null) _player.setSourceDeviceFile(_file!);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_state == PlayerState.playing) return _player.pause();
    if (_file == null) {
      setState(() {
        _loading = true;
        _failed = false;
      });
      try {
        final List<int> bytes = await Get.find<ApiClient>().getBytes(widget.url!);
        final File f = File('${Directory.systemTemp.path}/heybro_${widget.url.hashCode}.m4a');
        await f.writeAsBytes(bytes, flush: true);
        _file = f.path;
      } on ApiException {
        if (mounted) setState(() => _failed = true);
        return;
      } finally {
        if (mounted) setState(() => _loading = false);
      }
    }
    await _player.play(DeviceFileSource(_file!));
  }

  @override
  Widget build(BuildContext context) {
    final bool playing = _state == PlayerState.playing;
    final double total = _duration.inMilliseconds.toDouble();
    // After the end the player reports completed: show the bar empty and the full length again.
    final bool done = _state == PlayerState.completed;
    final double progress = total <= 0 || done ? 0 : (_position.inMilliseconds / total).clamp(0, 1);
    final Duration shown = playing || (!done && _position > Duration.zero) ? _position : _duration;
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 12, 6),
      decoration: BoxDecoration(color: const Color(0xFFEFF4FD), borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: playing ? '${widget.label} зогсоох' : '${widget.label} тоглуулах',
            onPressed: _loading ? null : _toggle,
            style: IconButton.styleFrom(backgroundColor: AppColors.primary, fixedSize: const Size(44, 44)),
            icon: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  _failed ? 'Тоглуулж чадсангүй, дахин оролдоно уу' : widget.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: _failed ? AppColors.sosText : AppColors.text,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 4,
                    backgroundColor: const Color(0xFFD3DEF5),
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            _duration == Duration.zero ? '' : clock(shown),
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
              fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          if (widget.onRemove != null)
            IconButton(
              tooltip: '${widget.label} устгах',
              onPressed: widget.onRemove,
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.sosText),
            ),
        ],
      ),
    );
  }
}

/// 75 s → "1:15"
String clock(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
