# CourtQueue

CourtQueue is an offline-first organizer for recreational badminton doubles. The repository contains three packages:

- The root package is the pure-Dart scheduling and billing engine.
- [badminton_queue_db/](badminton_queue_db/) is the Drift persistence package.
- [app/](app/) is the Flutter app and contains its platform runners.

Run each package's checks from its own directory. Use `dart analyze` and `dart test` in the root and database packages. Use `flutter analyze` and `flutter test` in `app/`. See the [app README](app/README.md) for launch instructions.
