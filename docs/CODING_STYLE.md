# Remas Land — Coding Style & Conventions

## 1. Naming Rules
- **Files**: `snake_case.dart` matching the main public class name.
  - Suffixes: `*_screen.dart`, `*_widget.dart`, `*_bloc.dart`, `*_event.dart`, `*_state.dart`, `*_cubit.dart`, `*_repository.dart`, `*_repository_impl.dart`, `*_dao.dart`, `*_table.dart`, `*_entity.dart`, `*_mapper.dart`.
- **Classes / Enums / Widgets**: `PascalCase`.
- **Members / Constants**: `camelCase`.
- **Booleans**: Read as conditions (`isLoading`, `hasUnread`, `useVisa`, `canCheckout`).
- **Functions / Methods**: Start with verbs (`fetchProducts`, `applyPromo`, `resolveDefaultProductSizes`).

## 2. File Size & Responsibility
- **Target limit**: Keep handwritten Dart files under **~300–350 lines** (exception: localization dictionaries `app_strings_*.dart`, seed data files, and generated `*.g.dart` / `*.freezed.dart`).
- **One primary public class/widget per file**. Extract reusable cards, sheets, and form fields into `features/<feature>/presentation/widgets/` or `lib/core/widgets/`.
- **Layer boundaries**: `presentation` -> `domain` -> `data` / `core`. Never import `features/*/presentation/` from `core/` or `data/`.

## 3. Constants, Theme & Strings
- **Colors**: Never write `Color(0x...)` outside `lib/app/theme/`. Use `context.colors` or `AppColors.*`.
- **Typography, Spacing, Radii, Shadows**: Always use `AppTypography`, `AppSpacing`, `AppRadii`, `AppShadows`.
- **Routes & Business Defaults**: Single source of truth in `lib/core/constants/app_constants.dart`.
- **Assets**: Single source of truth in `lib/core/constants/app_assets.dart`.
- **Strings**: Use `context.strings` (`AppStringsEn` / `AppStringsAr`). Always support both Arabic (RTL) and English (LTR) using directional widgets (`EdgeInsetsDirectional`, `PositionedDirectional`, `BorderDirectional`).

## 4. Errors, Logging & Async Hygiene
- **Failures**: Map persistence/domain errors through `Failure` subtypes in `lib/core/errors/failures.dart`.
- **Logging**: Never use `print()` or `debugPrint()` in production code. Use `dart:developer` `log(..., name: 'ClassName', error: error, stackTrace: stackTrace)`. Never log PII or secrets.
- **No empty `catch` blocks**: Always log or handle caught exceptions explicitly.
- **Async safety**: Check `if (!mounted) return;` after `await` in `State` methods; dispose all `TextEditingController`, `PageController`, `Timer`, and `StreamSubscription` instances.

## 5. Comments & Documentation
- Comment **WHY** (business rules, Figma quirks, invariants), never **WHAT**.
- Add `///` Dartdoc to public classes, public methods, and non-trivial helpers.
- Add a 3–5 line file-level doc comment at the top of main entry points and complex screens stating purpose, state source, and where sub-widgets live.
- Format TODOs as `// TODO(owner): reason — tracking/context`.

## 6. Checklist for Adding a New Feature or Screen
1. Check `lib/core/widgets/` for existing shared buttons, cards, badges, and state views (`AppLoadingView`, `AppEmptyView`, `AppErrorView`).
2. Handle all four UI states explicitly: **loading**, **empty**, **error**, and **success**.
3. Register the route in `AppConstants` and `app_router.dart`; wire DI in `app_dependencies.dart` if needed.
4. Add Arabic and English strings and verify RTL layout.
5. Run `dart format lib test`, `flutter analyze` (must be **0 issues**), and relevant unit/DB tests.
