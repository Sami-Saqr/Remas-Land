# AGENTS.md — Remas Land Engineering Rules

## 1. Project Identity & Scope
- **App**: Remas Land — bilingual (**Arabic default / RTL** & **English / LTR**), Light & Dark theme mobile e-commerce app (Android + iOS) for consumer and market/wholesale dairy shopping, running offline-first on local SQLite via **Drift** (`schemaVersion = 4`) with optional **Supabase** background catalog sync.
- **Architecture**: Feature-first Clean Architecture (`data` / `domain` / `presentation`) under `lib/features/<feature>/`, with shared infrastructure in `lib/core/` and app shell in `lib/app/`.
- **State & Navigation**: `flutter_bloc` (`Bloc` & `Cubit`, `MultiRepositoryProvider` / `MultiBlocProvider` in `lib/app/di/app_dependencies.dart`) for state management; `go_router` (4-tab glassy shell + root pushed routes) for declarative routing; `drift` (+ `sqlite3_flutter_libs`) for local persistence; `shared_preferences` (`PrefsService`) for lightweight preferences; `freezed` + `json_annotation` + `equatable` for immutable models/entities.

## 2. Coding & UI Standards
- **File size limit**: Keep every handwritten Dart file under ~300–350 lines (exceptions: `app_strings_*.dart`, seed data, generated `*.g.dart` / `*.freezed.dart`). Split large screens/widgets into focused widgets under `presentation/widgets/`.
- **Naming & Domain Glossary**: Follow `docs/CODING_STYLE.md` (including the official Arabic ↔ English Domain Glossary). Suffixes: `*_screen.dart`, `*_widget.dart`, `*_bloc.dart`, `*_event.dart`, `*_state.dart`, `*_cubit.dart`, `*_repository.dart`, `*_repository_impl.dart`, `*_dao.dart`, `*_table.dart`, `*_entity.dart`, `*_mapper.dart`.
- **No hardcoded values**: Never hardcode `Color(0x...)`, text styles, spacing, radii, shadows, or repeated UI strings outside `lib/app/theme/` and `lib/core/constants/`.
- **OOP & SOLID**: Use domain enums (`OrderStatus`, `PromoDiscountType`, `UserGender`, `UserAccountType`) instead of magic strings; keep money in integer **piasters** (`100 piasters = 1.00 EGP`); no static mutable business state; no `print()`/`debugPrint()` or empty `catch` blocks (use `dart:developer` `log`).
- **State handling**: Every async/list screen or widget MUST explicitly handle **loading**, **empty**, **error**, and **success** states.
- **Widget reuse**: Check `lib/core/widgets/` before creating a new shared button, card, badge, stepper, grid card, or bottom bar.
- **No new packages**: Do NOT add any package to `pubspec.yaml` without asking the user first.
- **Verification**: Always run `dart format lib test`, `flutter analyze` (0 issues), and relevant tests before finishing any task.

## 3. Token-Saving Session Workflow
1. **Session start**: Read ONLY `handover.md` + the specific doc(s) relevant to the task (e.g. `docs/CODE_MAP.md`, `docs/CODING_STYLE.md`, `docs/DESIGN_TOKENS.md`, `docs/SCREENS.md`).
2. **One milestone per session**: Complete only the active milestone; do not jump ahead.
3. **Targeted reads**: Never re-read the whole codebase; inspect only the files required for the current edit.
4. **Session end**: Update `handover.md` (keep under 60 lines) and check off completed work in `docs/MILESTONES.md`.
