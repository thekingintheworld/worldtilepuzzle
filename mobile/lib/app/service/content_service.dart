import 'package:get/get.dart';

import '../data/content/levels.dart';
import '../data/sample/sample_data.dart';
import '../game/models.dart';

/// The game content: words and levels.
///
/// Bundled in the app for now. Later it can load them from the API
/// (GET /api/words, GET /api/levels) and keep these as the fallback.
class ContentService extends GetxService {
  ContentService({List<LevelConfig>? levels, List<WordEntry>? words})
    : levels = levels ?? bundledLevels,
      words = words ?? sampleWords;

  final List<LevelConfig> levels;
  final List<WordEntry> words;

  late final Map<String, WordEntry> wordsById = {
    for (final word in words) word.id: word,
  };

  int get totalStars => levels.length * 3;
}
