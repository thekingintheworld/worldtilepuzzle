/// A logged-in player (role "user"). Guests have no Player.
class Player {
  final String name;

  /// Email or phone number used to log in.
  final String contact;

  const Player({required this.name, required this.contact});
}
