// Sample players for the Leaderboard (M13) until the backend has the
// leaderboard endpoint (THOUNG SOKET). Names and stars from the design.

/// One row: total stars, then total points (sum of best level scores).
class LeaderboardEntry {
  final String name;
  final int stars;
  final int points;

  /// True for the player using the app.
  final bool isYou;

  const LeaderboardEntry(
    this.name,
    this.stars,
    this.points, {
    this.isYou = false,
  });
}

const sampleLeaderboard = [
  LeaderboardEntry('Chantha', 34, 14250),
  LeaderboardEntry('Bopha', 31, 12980),
  LeaderboardEntry('Vanna', 29, 11870),
  LeaderboardEntry('Sokha', 27, 10920),
  LeaderboardEntry('Makara', 25, 9860),
  LeaderboardEntry('Pich', 24, 9310),
  LeaderboardEntry('Rithy', 22, 8440),
  LeaderboardEntry('Nary', 21, 7990),
  LeaderboardEntry('Kosal', 20, 7560),
  LeaderboardEntry('Sreypov', 19, 7380),
  LeaderboardEntry('Dara', 17, 6540),
  LeaderboardEntry('Malis', 15, 5710),
  LeaderboardEntry('Vibol', 12, 4380),
  LeaderboardEntry('Kanha', 9, 3050),
];
