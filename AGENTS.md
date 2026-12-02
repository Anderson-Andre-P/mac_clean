# AGENTS.md

Short cross-tool summary for AI coding agents. Claude Code reads `CLAUDE.md`
(the full version) and the skills in `.claude/skills/`.

- **What:** Mac Clean, a macOS disk cleaner in Flutter — feature-first Clean
  Architecture, Bloc only, get_it, go_router, light/dark design system, a
  Swift bridge only for what Dart cannot do.
- **Safety:** everything goes to the Trash, only through `SafeTrash`
  (`core/system`), except iOS simulators (`SimulatorTool`, one at a time); never source control, lock files or signing keys.
- **Layers:** `domain` is pure Dart; `data` implements `domain`;
  `presentation` never imports `data`; features never import each other or
  `lib/app`; `core/` never imports features except `core/di`.
- **State:** Bloc for everything — no Cubit, provider or ChangeNotifier.
- **Errors:** usecases return `Result<T>` and never throw.
- **UI:** no string, colour, spacing, size or asset literals in widgets — use
  `*_strings.dart`, `core/theme` tokens and `core/constants/assets`; build
  screens from `core/widgets`; check both themes. Tokens keep the same
  size at any window; pages use `AppPage` and `AppAdaptiveRow` and are tested
  on every size of `test/helpers/desktop_screen.dart`.
- **JSON:** hand-written `fromJson`/`toJson`, no code generation.
- **Language:** code and docs in English, UI copy in pt-BR and English (`.arb`), commits in
  Portuguese (`tipo(escopo): mensagem`), never an attribution trailer.
- **Done means:** `bash scripts/analyze.sh` and `bash scripts/test.sh` pass,
  `check-layers` and `audit-golden-rules` report nothing new.
- **Never:** push, create branches, run emulators/devices, or add a
  dependency without asking.
