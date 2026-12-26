import 'package:get/get.dart';

import '../data/models/player.dart';
import '../data/sample/sample_data.dart';

/// Who is playing: a logged-in user, or a guest (user == null).
///
/// For now there is no backend: Login and Register (M3) accept any email or
/// phone number and sign in on the phone only.
/// TODO(SOKET): call POST /api/auth/login and /register, keep the JWT.
class AuthService extends GetxService {
  /// The app starts as a guest. Tests can start with a user.
  AuthService({Player? startWith}) {
    user.value = startWith;
  }

  final user = Rxn<Player>();

  bool get isGuest => user.value == null;

  /// Signs in [contact] (email or phone). The demo number gets the demo
  /// player's name.
  void logIn(String contact) => user.value = contact == demoPlayer.contact
      ? demoPlayer
      : Player(name: nameFrom(contact), contact: contact);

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

  void logOut() => user.value = null;
}
