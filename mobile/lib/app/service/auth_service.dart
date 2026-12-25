import 'package:get/get.dart';

import '../data/models/player.dart';
import '../data/sample/sample_data.dart';

/// Who is playing: a logged-in user, or a guest (user == null).
///
/// For now there is no backend: "log in" just signs in the demo player, so
/// the user and guest versions of the screens can both be shown. The Login /
/// Register task (M3) replaces [logInDemo] with the real login.
class AuthService extends GetxService {
  AuthService({Player? startWith = demoPlayer}) {
    user.value = startWith;
  }

  final user = Rxn<Player>();

  bool get isGuest => user.value == null;

  /// TODO(SOKET): open the Login screen (M3) here once it exists.
  void logInDemo() => user.value = demoPlayer;

  void logOut() => user.value = null;
}
