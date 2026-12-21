# Blood Donor Finder

Bilingual (English & Nepali) blood donor finder app for Nepal, built with Flutter, BLoC, Clean Architecture, `go_router`, `get_it` + `injectable`, and Supabase.

## Flavors

- **dev**: Display name `Blood Donor Finder Dev`, app ID suffix `.dev`, entry point `lib/main_dev.dart`, env file `.env.dev`.
- **prod**: Display name `Blood Donor Finder`, entry point `lib/main_prod.dart`, env file `.env.prod`.

## Environment Setup

Copy `.env.example` to `.env.dev` and `.env.prod` (git-ignored) and fill in:
- `SUPABASE_URL`
- `SUPABASE_PUBLISHABLE_KEY`

Never put secret or `service_role` keys in `.env.dev`, `.env.prod`, or `.env.example`.

## Common Commands

### Run
```sh
# Dev flavor
flutter run --flavor dev -t lib/main_dev.dart

# Prod flavor
flutter run --flavor prod -t lib/main_prod.dart
```

### Code Generation & Localization
```sh
# Generate injectable / DI code
dart run build_runner build -d

# Generate localization files (en + ne)
flutter gen-l10n
```

### Quality Checks
```sh
flutter analyze
flutter test
```

### Build (Examples)
```sh
flutter build apk --flavor dev -t lib/main_dev.dart
flutter build apk --flavor prod -t lib/main_prod.dart
```
