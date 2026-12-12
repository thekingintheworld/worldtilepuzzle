# mobile – Khmer Word Mahjong (player app)

Flutter app for players. Uses **GetX** (routes, state, dependency injection), **Dio** (HTTP) and **flutter_secure_storage** (auth token).

Setup and how to run with the backend: see the root [README.md](../README.md).

## Top level

```
mobile/
├── lib/               ← all Dart code
├── assets/images/     ← tile images, backgrounds, logo
├── test/              ← widget tests (use a fake ApiProvider, no backend needed)
├── android/ ios/      ← platform shells (mostly auto-generated)
├── pubspec.yaml       ← dependencies, assets
└── analysis_options.yaml
```

## lib/ (GetX CLI layout)

```
lib/
├── main.dart                       ← sets up dependencies, launches GetMaterialApp
└── app/
    ├── dependency_injection.dart   ← registers StorageService + ApiProvider permanently
    ├── data/
    │   ├── models/                 ← data classes with fromJson (HealthStatus, later Word, Level, User...)
    │   └── providers/
    │       └── api_provider.dart   ← one Dio client, one method per backend endpoint
    ├── service/
    │   └── storage_service.dart    ← wraps flutter_secure_storage (holds the JWT token)
    ├── routes/
    │   ├── app_routes.dart         ← route names (/home, later /login, /levels, /game ...)
    │   └── app_pages.dart          ← route → page + binding; initial = /home
    └── modules/                    ← one folder per screen
        └── home/
            ├── bindings/           ← creates the controller for this screen
            ├── controllers/        ← state + logic (GetxController)
            └── views/              ← UI only (GetView<Controller>)
```

## Adding a new screen (example: `levels`)

1. Create `lib/app/modules/levels/` with `bindings/levels_binding.dart`, `controllers/levels_controller.dart`, `views/levels_view.dart` (copy the `home` module).
2. Add the route name in `routes/app_routes.dart` (`Routes.levels` / `_Paths.levels = '/levels'`).
3. Add a `GetPage` in `routes/app_pages.dart`.
4. Navigate with `Get.toNamed(Routes.levels)`.

## Adding a new API call

1. Add a model in `data/models/` with a `fromJson` factory.
2. Add a method in `data/providers/api_provider.dart`, e.g. `Future<List<Level>> getLevels()`.
3. Call it from a controller, never from a view.

## Rules

- File and folder names: `snake_case` (e.g. `level_select/`, `word_tile.dart`).
- Views have no logic: they read from the controller with `Obx` / `controller.x`.
- Before a PR: `flutter analyze` and `flutter test` must pass.
