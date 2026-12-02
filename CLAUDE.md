# CLAUDE.md

Guidance for Claude Code when working in this repository.

## Project

**Mac Clean** — a free, open-source macOS disk cleaner. Flutter UI, Dart domain
and a Swift bridge (`macos/Runner/MainFlutterWindow.swift`) only for what Dart
cannot do. Feature-first Clean Architecture, Bloc, DI, typed errors, go_router,
a light/dark design system (tokens + widgets). No backend, no flavors, no
network access.

## Safety (never weaken)

- Everything goes to the Trash, and only through `SafeTrash`
  (`lib/core/system/safe_trash.dart`), which re-checks right before moving.
  The only exception, approved by the human: iOS simulators, deleted for good
  by `simctl` through `SimulatorTool`, one at a time, by id, never `all`.
- Source control, lock files and signing keys are never removed; builds and
  very large files are individual choices.
- Amber is never preselected; red can never be selected.
- Tests use temporary folders and a fake Trash, never the real disk.

## Skills

Project skills live in `.claude/skills/` and load by task; their project
values are in `.claude/skill-config/`. The golden rules below stay here
because they must hold even when a skill is not loaded.

| When you are… | Use the skill |
|---|---|
| creating or moving a feature, adding a file, wiring DI | `flutter-clean-architecture`, then `check-layers` |
| writing a Bloc, event or state | `flutter-bloc-state` |
| writing a usecase, repository, entity, model or JSON mapping, or handling decimals | `dart-result-and-models` |
| adding local persistence, an outbox or sync (adds sembast/sqflite first) | `flutter-offline-first` |
| writing a screen or widget (strings, colours, spacing, assets) | `flutter-ui-constants` |
| writing or fixing a test | `flutter-testing-conventions` |
| committing | `git-commit-conventions` |
| before handing work back | `check-layers` + `audit-golden-rules` (python3 scripts; baselines in `.claude/skill-config/`) |

## Golden rules

1. **Dependency flow.** `domain` imports only the Dart SDK, `package:equatable`
   and pure-Dart `core/` files (`core/error`, `core/usecase`,
   `core/utils`, `core/logging/app_logger.dart`)
   — never `data`, Flutter or a plugin. `data` implements `domain`
   interfaces. `presentation` depends on `domain` and `application`, never
   on `data`. No feature imports another feature, and features never import
   `lib/app`. `core/` never imports a feature — except `core/di`, the
   composition root.
2. **Bloc is the only state manager.** Every state holder — feature-level or
   screen-local UI state — is a `Bloc` (events in, states out). No Cubit, no
   `provider`, no `ChangeNotifier`. Widgets read blocs through
   `BlocProvider`, never through `sl` directly.
3. **Usecases never throw.** They return the sealed `Result<T>`
   (`Success` / `ResultFailure`); repositories throw `AppException`s and
   `mapExceptionToFailure` turns them into `Failure`s.
4. **No literals in widgets.** User-facing strings go to per-feature
   `*_strings.dart` (shared ones in `core/constants/strings/`); colours,
   spacing, radius, sizes, durations and text styles come from
   `core/theme` (`context.colors`, `AppSpacing`, `AppRadius`, `AppSizes`,
   `AppDurations`, `AppTypography`); asset paths from
   `core/constants/assets/`. Screens are built from `core/widgets`.
   Tokens keep the design-system numbers at any window size (the design frame
   is the window itself, see `lib/app/app.dart`): a widget writes
   `AppSpacing.lg`, never `16.w`. Tokens are getters, so they are not `const`.
   Pages use `AppPage` and `AppAdaptiveRow`, and are tested on every size of
   `test/helpers/desktop_screen.dart` with larger text.
5. **Both themes, always.** Light and dark differ only in colours
   (`AppColors.light` / `AppColors.dark`) and shadows (dark has none). Every
   new widget is checked in both.
6. **`fromJson` / `toJson` are hand-written** in `data/` models — no code
   generation.
7. **Never invent a dependency version.** Only what is in `pubspec.yaml`.
   Adding a dependency requires asking the human first.
8. **Everything in English** — code, comments, agent docs. User-facing copy is
   pt-BR and English, in `lib/core/l10n/arb/app_{pt,en}.arb` (a key goes to
   both; `flutter gen-l10n` writes `generated/`). Widgets read it only through
   `*_strings.dart`, which read `L10n.current`; texts are getters, so they are
   not `const`. Commit messages in Portuguese.
9. **Before claiming work done:** `bash scripts/analyze.sh` clean,
   `bash scripts/test.sh` green, `check-layers` and `audit-golden-rules`
   report nothing new.

## Adding a feature

1. `lib/features/<feature>/{domain,data,application,presentation}` — entity
   and repository interface in `domain`, implementation in `data`, usecases in
   `domain/usecases`, Blocs in `application`, pages/widgets/strings in
   `presentation`.
2. `lib/features/<feature>/<feature>_feature.dart` with
   `void register<Feature>Feature(GetIt sl)`; call it from
   `setupDependencies` in `lib/core/di/injection_container.dart`.
3. Add the path to `lib/app/navigation/app_routes.dart` and a `GoRoute` in
   `app_router.dart` (create the page's Bloc there with `BlocProvider`, pass
   navigation in as callbacks).
4. Tests mirror `lib/` under `test/`.

## Guardrails

`.claude/settings.json` enforces the mechanical ones: confirmation before
destructive git commands, `flutter build`, `flutter clean`, `dart fix` and
dependency changes; branch creation, merges, rebases, pushes, emulator
launches and device integration tests are denied; `.claude/hooks/` blocks
attribution trailers and PRs into anything but `prAllowedBases`. The rest:

- **Scope discipline.** Only modify files the current task requires.
- **Never start `flutter run`, emulators or device tests on your own.**
- **Commit locally**; pushing, branches and promotion are the human's.

## Commands

```bash
flutter pub get
bash scripts/run.sh                 # flutter run on this Mac — human only
bash scripts/analyze.sh             # format check + analyze
bash scripts/test.sh                # tests + per-feature summary
bash scripts/build.sh               # macOS release app
python3 .claude/skills/check-layers/scripts/check_layers.py
python3 .claude/skills/audit-golden-rules/scripts/audit_rules.py
python3 tool/validate_skills.py
```

## Where things live

```
lib/
  main.dart            bootstrap: DI, theme, router, runApp
  app/                 App (theme, language) + navigation/ (routes, window shell)
  core/                constants/ di/ error/ l10n/ logging/ storage/ system/ theme/
                       usecase/ utils/ widgets/
  features/
    cleanup/           scan, review and move caches to the Trash
    apps/              installed apps: clear cache, uninstall
    inventory/         projects, packages, emulators, files: one by one
    space_map/         read-only folder sizes
    welcome/           first run
    home/              sidebar
    settings/          theme, language, limits, folders, version
assets/                images/ vectors/ audios/ fonts/ rules/
macos/Runner/          window and Swift bridge
scripts/  tool/  .claude/  .githooks/
```
