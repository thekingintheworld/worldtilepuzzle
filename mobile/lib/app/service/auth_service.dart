import 'dart:convert';

import 'package:get/get.dart';

import '../data/models/player.dart';
import '../data/sample/sample_data.dart';
import 'local_store.dart';

/// Who is playing: a logged-in user, or a guest (user == null).
///
/// For now there is no backend: Login and Register (M3) accept any email or
/// phone number and sign in on the phone only. Who is logged in is saved on
/// the phone, so the player stays logged in after closing the app.
/// TODO(SOKET): call POST /api/auth/login and /register, keep the JWT
/// (StorageService) instead of the saved name and contact.
class AuthService extends GetxService {
  /// Starts with [startWith] (tests), else whoever was logged in last time,
  /// else a guest.
  AuthService({Player? startWith, LocalStore? store})
    : _store = store ?? MemoryStore() {
    user.value = startWith ?? _read();
  }

  static const key = 'session';

  final LocalStore _store;

  final user = Rxn<Player>();

  bool get isGuest => user.value == null;

  /// Signs in [contact] (email or phone). The demo number gets the demo
  /// player's name.
  void logIn(String contact) {
    final player = contact == demoPlayer.contact
        ? demoPlayer
        : Player(name: nameFrom(contact), contact: contact);
    _store.write(
      key,
      jsonEncode({'name': player.name, 'contact': player.contact}),
    );
    user.value = player;
  }

  /// "sokha@email.com" → "Sokha", "012 345 678" → "Player 678".
  static String nameFrom(String contact) {
    if (contact.contains('@')) {
      final name = contact.split('@').first;
      if (name.isEmpty) return 'Player';
      return name[0].toUpperCase() + name.substring(1);
    }
    final digits = contact.replaceAll(RegExp(r'\D'), '');
    return digits.length < 3
        ? 'Player'
        : 'Player ${digits.substring(digits.length - 3)}';
  }

  void logOut() {
    _store.remove(key);
    user.value = null;
  }

  Player? _read() {
    final text = _store.read(key);
    if (text == null) return null;
    try {
      final json = jsonDecode(text) as Map<String, dynamic>;
      final contact = json['contact'] as String;
      if (contact == demoPlayer.contact) return demoPlayer;
      return Player(name: json['name'] as String, contact: contact);
    } on Object {
      return null;
    }
  }
}
