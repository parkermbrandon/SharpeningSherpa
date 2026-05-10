// Drift placeholder. The repositories in `lib/features/knives` and
// `lib/features/history` currently use in-memory stubs.
//
// TODO(turn-2): adopt drift / drift_dev (`drift: ^x.y.z`,
// `drift_dev: ^x.y.z` in pubspec.yaml). Define `Knives` and `Sessions`
// tables matching the freezed models, generate `app_database.g.dart`,
// and drop in concrete `DriftKnifeRepository` / `DriftSessionRepository`
// behind the existing repository providers.
//
// Keeping this file empty (rather than absent) so the import path is
// stable when turn 2 fills it in.
