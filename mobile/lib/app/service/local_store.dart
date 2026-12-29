import 'package:shared_preferences/shared_preferences.dart';

/// Small key → text store on the phone, used to save progress, settings and
/// who is logged in, so nothing is lost when the app is closed.
///
/// Reads are instant (everything is loaded when the app starts). Writes go
/// to the phone in the background.
abstract class LocalStore {
  String? read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

/// The real store: shared_preferences (SharedPreferences on Android,
/// NSUserDefaults on iOS).
class PrefsStore implements LocalStore {
  PrefsStore(this._prefs);

  /// Loads everything saved on the phone. Call once in main().
  static Future<PrefsStore> open() async =>
      PrefsStore(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  @override
  String? read(String key) => _prefs.getString(key);

  @override
  Future<void> write(String key, String value) => _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// Keeps everything in memory. Used by tests, and as the default so a
/// service works without a store.
class MemoryStore implements LocalStore {
  MemoryStore([Map<String, String>? values]) : values = values ?? {};

  final Map<String, String> values;

  @override
  String? read(String key) => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);
}
