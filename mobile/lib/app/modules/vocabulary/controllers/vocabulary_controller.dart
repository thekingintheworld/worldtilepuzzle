import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../game/khmer.dart';
import '../../../game/models.dart';
import '../../../game/progress.dart';
import '../../../routes/app_pages.dart';
import '../../../service/auth_service.dart';
import '../../../service/content_service.dart';
import '../../../service/progress_service.dart';

enum VocabFilter {
  all('All'),
  favourites('Favourites'),
  tier1('Tier 1'),
  tier2('Tier 2'),
  tier3('Tier 3');

  const VocabFilter(this.label);
  final String label;
}

/// A word the player has found, with what we know about it.
class LearnedWord {
  final WordEntry word;
  final WordProgress progress;

  const LearnedWord(this.word, this.progress);
}

/// M11 Vocabulary: the words the player has learned.
class VocabularyController extends GetxController {
  VocabularyController(this._content, this._progress, this._auth);

  final ContentService _content;
  final ProgressService _progress;
  final AuthService _auth;

  final searchField = TextEditingController();
  final query = ''.obs;
  final filter = VocabFilter.all.obs;

  @override
  void onInit() {
    super.onInit();
    searchField.addListener(() => query.value = searchField.text);
  }

  @override
  void onClose() {
    searchField.dispose();
    super.onClose();
  }

  bool get isGuest => _auth.isGuest;

  int get total => _content.words.length;

  /// Newest first. Words that are no longer in the content are skipped.
  List<LearnedWord> get learned {
    final list = [
      for (final MapEntry(:key, :value)
          in _progress.progress.value.vocabulary.entries)
        if (_content.wordsById[key] case final word?) LearnedWord(word, value),
    ];
    list.sort((a, b) => b.progress.firstFound.compareTo(a.progress.firstFound));
    return list;
  }

  /// Whole percent of all words learned, for the header pill.
  int percentOf(int learnedCount) =>
      total == 0 ? 0 : (learnedCount * 100 / total).round();

  /// The learned words that match the search text and the filter chip.
  List<LearnedWord> visible(List<LearnedWord> words) {
    final q = clean(query.value).toLowerCase();
    return [
      for (final w in words)
        if (_matchesFilter(w, filter.value) &&
            (q.isEmpty || _matchesQuery(w.word, q)))
          w,
    ];
  }

  static bool _matchesFilter(LearnedWord w, VocabFilter f) => switch (f) {
    VocabFilter.all => true,
    VocabFilter.favourites => w.progress.favourite,
    VocabFilter.tier1 => w.word.tier == 1,
    VocabFilter.tier2 => w.word.tier == 2,
    VocabFilter.tier3 => w.word.tier == 3,
  };

  static bool _matchesQuery(WordEntry word, String q) =>
      word.word.contains(q) ||
      word.roman.toLowerCase().contains(q) ||
      word.meaning.toLowerCase().contains(q);

  void toggleFavourite(String wordId) => _progress.toggleFavourite(wordId);

  void logIn() => Get.toNamed(Routes.login);
}
