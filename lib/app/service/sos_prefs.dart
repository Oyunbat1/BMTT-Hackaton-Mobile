import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Emergency settings kept on this phone: how long the button is held, whether the alert carries the
/// GPS position, and which sound plays. Also the vibration and sound helpers the alert uses.
class SosPrefs extends GetxService {
  static const MethodChannel _native = MethodChannel('heybro/sos');

  /// Sound id (`assets/sounds/<id>.wav`) and its name. 'none' plays nothing.
  static const Map<String, String> sounds = <String, String>{
    'none': 'Чимээгүй',
    'siren': 'Дохиолол',
    'beep': 'Богино дохио',
    'bell': 'Хонх',
  };

  /// 0 = one tap sends at once.
  static const List<int> holdChoices = <int>[5, 3, 0];

  final GetStorage _box = GetStorage();
  final AudioPlayer _player = AudioPlayer();

  late final RxInt holdSeconds = (_box.read<int>('sosHold') ?? 5).obs;
  late final RxBool sendLocation = (_box.read<bool>('sosLocation') ?? false).obs;

  /// Student: plays on their own phone when the alert goes out.
  late final RxString sentSound = (_box.read<String>('sosSentSound') ?? 'none').obs;

  /// Staff: plays when an urgent alert arrives while the app is open.
  // ponytail: with the app closed Android plays the system notification sound. A sound per choice
  // needs one notification channel per sound and the server to know each phone's choice.
  late final RxString alertSound = (_box.read<String>('sosAlertSound') ?? 'bell').obs;

  static String holdLabel(int seconds) => seconds == 0 ? 'Шууд (нэг товшилт)' : '$seconds секунд';

  void setHold(int seconds) {
    holdSeconds.value = seconds;
    _box.write('sosHold', seconds);
  }

  void setSentSound(String id) => _setSound(sentSound, 'sosSentSound', id);
  void setAlertSound(String id) => _setSound(alertSound, 'sosAlertSound', id);

  void _setSound(RxString into, String key, String id) {
    into.value = id;
    _box.write(key, id);
    play(id); // preview
  }

  Future<void> play(String id) async {
    try {
      await _player.stop();
      if (id != 'none') await _player.play(AssetSource('sounds/$id.wav'));
    } catch (_) {
      // No audio device (tests, web without a tap): the alert itself must still go out.
    }
  }

  /// Turning it on asks for the permission now, so the alert itself never waits on a dialog.
  /// Returns an error to show, or null.
  Future<String?> setLocation(bool on) async {
    if (on) {
      try {
        LocationPermission p = await Geolocator.checkPermission();
        if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
        if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
          return 'Байршлын зөвшөөрөл өгөөгүй байна. Утасны тохиргооноос зөвшөөрнө үү.';
        }
        if (!await Geolocator.isLocationServiceEnabled()) {
          await Geolocator.openLocationSettings();
          if (!await Geolocator.isLocationServiceEnabled()) return 'Утасныхаа байршлыг (GPS) асаана уу.';
        }
      } catch (_) {
        return 'Байршлыг асааж чадсангүй.';
      }
    }
    sendLocation.value = on;
    await _box.write('sosLocation', on);
    return null;
  }

  /// The position to send with an alert, or null (off, no permission, GPS off, no fix in 5 s).
  /// Never throws and never opens a dialog: the alert must not wait on it.
  Future<Position?> position() async {
    if (!sendLocation.value) return null;
    try {
      final LocationPermission p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) return null;
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 5)),
      );
    } catch (_) {
      try {
        return await Geolocator.getLastKnownPosition();
      } catch (_) {
        return null;
      }
    }
  }

  /// Vibrates for [ms]. Android uses the real vibrator (MainActivity.kt): Flutter's HapticFeedback
  /// there is only a faint tick, and nothing at all when the phone's touch feedback is off.
  static void buzz(int ms) {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      _native.invokeMethod<void>('vibrate', ms).catchError((Object _) {});
    } else if (ms >= 300) {
      HapticFeedback.vibrate();
    } else if (ms >= 60) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.mediumImpact();
    }
  }
}
