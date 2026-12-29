import 'dart:convert';

import 'package:get/get.dart';

import 'local_store.dart';

/// App settings (M15) and what the player has already seen.
///
/// Saved on the phone for everyone, guests too (GAME_LOGIC.md Part 8:
/// settings are not progress). Every change is saved right away.
class SettingsService extends GetxService {
  SettingsService({bool onboardingSeen = false, LocalStore? store})
    : _store = store ?? MemoryStore() {
    _load();
    if (onboardingSeen) this.onboardingSeen.value = true;
  }

  static const key = 'settings';

  final LocalStore _store;

  /// The player has seen (or skipped) How to Play (M2).
  final onboardingSeen = false.obs;

  /// 'en' or 'km'. TODO: translate the app texts (only stored for now).
  final language = 'en'.obs;

  final music = true.obs;
  final soundEffects = true.obs;
  final vibration = true.obs;

  /// Bigger writing on the tiles.
  final largeKhmerText = false.obs;
  final highContrast = false.obs;

  /// Special tile tips already shown ('gold', 'clock', 'ice', 'fog').
  final seenTips = <String>{}.obs;

  @override
  void onInit() {
    super.onInit();
    everAll([
      onboardingSeen,
      language,
      music,
      soundEffects,
      vibration,
      largeKhmerText,
      highContrast,
      seenTips,
    ], (_) => _save());
  }

  Map<String, Object?> toJson() => {
    'onboardingSeen': onboardingSeen.value,
    'language': language.value,
    'music': music.value,
    'soundEffects': soundEffects.value,
    'vibration': vibration.value,
    'largeKhmerText': largeKhmerText.value,
    'highContrast': highContrast.value,
    'seenTips': seenTips.toList(),
  };

  void _save() => _store.write(key, jsonEncode(toJson()));

  void _load() {
    final text = _store.read(key);
    if (text == null) return;
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      bool flag(String name, bool fallback) => json[name] as bool? ?? fallback;
      onboardingSeen.value = flag('onboardingSeen', false);
      language.value = json['language'] as String? ?? 'en';
      music.value = flag('music', true);
      soundEffects.value = flag('soundEffects', true);
      vibration.value = flag('vibration', true);
      largeKhmerText.value = flag('largeKhmerText', false);
      highContrast.value = flag('highContrast', false);
      seenTips.addAll(
        (json['seenTips'] as List? ?? const []).whereType<String>(),
      );
    } on Object {
      // A broken save: keep the defaults.
    }
  }
}
