// Progress, settings and who is logged in are saved on the phone, so they
// are still there after the app is closed and opened again.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:khmer_word_mahjong/app/data/content/words.dart';
import 'package:khmer_word_mahjong/app/data/sample/sample_data.dart';
import 'package:khmer_word_mahjong/app/game/progress.dart';
import 'package:khmer_word_mahjong/app/service/auth_service.dart';
import 'package:khmer_word_mahjong/app/service/local_store.dart';
import 'package:khmer_word_mahjong/app/service/progress_service.dart';
import 'package:khmer_word_mahjong/app/service/settings_service.dart';

final now = DateTime(2026, 12, 29, 10);

typedef App = ({
  AuthService auth,
  ProgressService progress,
  SettingsService settings,
});

/// Starts the app's services on [store], like opening the app again.
Future<App> openApp(LocalStore store) async {
  await pumpEventQueue(); // let the last writes finish
  Get.reset();
  Get.testMode = true;
  final settings = Get.put(SettingsService(store: store));
  final auth = Get.put(AuthService(store: store));
  final progress = Get.put(
    ProgressService(auth, store: store, clock: () => now),
  );
  return (auth: auth, progress: progress, settings: settings);
}

void main() {
  tearDown(Get.reset);

  group('PlayerProgress JSON', () {
    test('everything comes back the same', () {
      final before = PlayerProgress(
        levels: {
          1: const LevelProgress(stars: 3, bestScore: 900),
          5: const LevelProgress(stars: 1, bestScore: 250),
        },
        vocabulary: {
          's01': WordProgress(firstFound: now, timesMatched: 4),
          's02': WordProgress(firstFound: now, favourite: true),
        },
        achievements: {'onFire': now},
        daily: DailyProgress(lastPlayed: now, streak: 6, bestScore: 1200),
        bestCombo: 3,
      );
      final text = jsonEncode(before.toJson());
      final after = PlayerProgress.fromJson(
        jsonDecode(text) as Map<String, dynamic>,
      );

      expect(after.starsOf(1), 3);
      expect(after.levels[1]!.bestScore, 900);
      expect(after.starsOf(5), 1);
      expect(after.totalStars, 4);
      expect(after.vocabulary['s01']!.timesMatched, 4);
      expect(after.vocabulary['s01']!.firstFound, now);
      expect(after.vocabulary['s02']!.favourite, isTrue);
      expect(after.hasAchievement('onFire'), isTrue);
      expect(after.dailyStreak(now), 6);
      expect(after.dailyBestToday(now), 1200);
      expect(after.bestCombo, 3);
    });

    test('empty progress comes back empty', () {
      final after = PlayerProgress.fromJson(
        jsonDecode(jsonEncode(PlayerProgress.empty.toJson())),
      );
      expect(after.totalStars, 0);
      expect(after.wordsLearned, 0);
      expect(after.daily.lastPlayed, isNull);
    });
  });

  group('after closing and opening the app', () {
    test('a guest keeps their stars and words', () async {
      final store = MemoryStore();
      var app = await openApp(store);
      app.progress.recordRound(
        wordIds: [bundledWords[0].id, bundledWords[1].id],
        won: true,
        level: 1,
        stars: 2,
        score: 400,
        bestCombo: 2,
      );

      app = await openApp(store);
      expect(app.auth.isGuest, isTrue);
      final p = app.progress.progress.value;
      expect(p.starsOf(1), 2);
      expect(p.levels[1]!.bestScore, 400);
      expect(p.wordsLearned, 2);
      expect(p.bestCombo, 2);
    });

    test('a user stays logged in with their own progress', () async {
      final store = MemoryStore();
      var app = await openApp(store);
      app.auth.logIn('dara@email.com');
      expect(app.progress.progress.value.totalStars, 0, reason: 'new user');
      app.progress.recordRound(
        wordIds: [bundledWords[0].id],
        won: true,
        level: 1,
        stars: 3,
        score: 800,
      );

      app = await openApp(store);
      expect(app.auth.user.value?.name, 'Dara');
      expect(app.progress.progress.value.starsOf(1), 3);

      app.auth.logOut();
      expect(app.progress.progress.value.totalStars, 0, reason: 'guest');
      app = await openApp(store);
      expect(app.auth.isGuest, isTrue, reason: 'log out is remembered');

      app.auth.logIn('dara@email.com');
      expect(app.progress.progress.value.starsOf(1), 3, reason: 'still saved');
    });

    test(
      'the demo player starts with the demo progress, then keeps changes',
      () async {
        final store = MemoryStore();
        var app = await openApp(store);
        app.auth.logIn(demoPlayer.contact);
        final demo = demoProgress(now);
        expect(app.progress.progress.value.totalStars, demo.totalStars);

        final word = demo.vocabulary.keys.first;
        final wasFavourite = demo.vocabulary[word]!.favourite;
        app.progress.toggleFavourite(word);

        app = await openApp(store);
        expect(app.auth.user.value, demoPlayer);
        expect(
          app.progress.progress.value.vocabulary[word]!.favourite,
          !wasFavourite,
        );
      },
    );

    test('register moves the guest progress into the new account', () async {
      final store = MemoryStore();
      var app = await openApp(store);
      app.progress.recordRound(
        wordIds: [bundledWords[0].id],
        won: true,
        level: 1,
        stars: 1,
        score: 100,
      );
      app.progress.moveGuestTo('sokha@email.com');
      app.auth.logIn('sokha@email.com');

      app = await openApp(store);
      expect(app.progress.progress.value.starsOf(1), 1);
      app.auth.logOut();
      expect(app.progress.progress.value.totalStars, 0, reason: 'fresh guest');
    });

    test('settings and seen tips are kept', () async {
      final store = MemoryStore();
      var app = await openApp(store);
      expect(app.settings.onboardingSeen.value, isFalse);
      app.settings.onboardingSeen.value = true;
      app.settings.music.value = false;
      app.settings.language.value = 'km';
      app.settings.largeKhmerText.value = true;
      app.settings.seenTips.add('gold');

      app = await openApp(store);
      expect(app.settings.onboardingSeen.value, isTrue);
      expect(app.settings.music.value, isFalse);
      expect(app.settings.soundEffects.value, isTrue);
      expect(app.settings.language.value, 'km');
      expect(app.settings.largeKhmerText.value, isTrue);
      expect(app.settings.seenTips, {'gold'});
    });

    test('a broken save does not stop the app', () async {
      final store = MemoryStore({
        ProgressService.keyOf('guest'): '{not json',
        SettingsService.key: '[1, 2',
        AuthService.key: 'oops',
      });
      final app = await openApp(store);
      expect(app.auth.isGuest, isTrue);
      expect(app.progress.progress.value.totalStars, 0);
      expect(app.settings.music.value, isTrue);
    });
  });

  test('PrefsStore saves with shared_preferences', () async {
    SharedPreferences.setMockInitialValues({});
    var store = await PrefsStore.open();
    await store.write('a', 'hello');
    store = await PrefsStore.open();
    expect(store.read('a'), 'hello');
    await store.remove('a');
    expect(store.read('a'), isNull);
  });
}
