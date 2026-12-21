# Blood Donor Finder: Agent Rules

Read this file and PROGRESS.md before every task. Follow them exactly.

## Stack
Flutter, flutter_bloc (BLoC/Cubit), get_it + injectable (+ injectable_generator), go_router,
flutter_screenutil (design size 390x844), supabase_flutter, flutter_dotenv, intl (en + ne), fpdart (Either).

## Flavors and environment
- Two flavors: `dev` and `prod`. Entry points: `lib/main_dev.dart`, `lib/main_prod.dart`.
- Android app id suffix `.dev` and iOS bundle id suffix `.dev` for dev; app name "Blood Donor Finder Dev" / "Blood Donor Finder".
- Run: `flutter run --flavor dev -t lib/main_dev.dart` (and `prod`).
- Config comes from `.env.dev` / `.env.prod` (git-ignored). `.env.example` is committed.
- Keys allowed in the app: SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY only.
  NEVER put a secret key or service_role key in the app or in any .env file of this repo.
- Read config only through `core/config/app_env.dart`. No `dotenv.env[...]` elsewhere.

## Folder structure
lib/
  main_dev.dart, main_prod.dart, bootstrap.dart
  app/            app.dart, router/, di/ (injection.dart, injection.config.dart)
  core/           config/, error/ (Failure, exceptions), usecase/, theme/, widgets/, utils/, constants/
  features/<feature>/
    data/         datasources/, models/, repositories/ (implementations)
    domain/       entities/, repositories/ (contracts), usecases/
    presentation/ bloc/ (or cubit/), pages/, widgets/
  l10n/           app_en.arb, app_ne.arb (+ generated files)

## Clean Architecture rules
- domain: pure Dart. No Flutter, Supabase or JSON code.
- data: Supabase calls ONLY in datasources. Repositories convert exceptions to Failure and return Either<Failure, T>.
- presentation: widgets talk to Bloc/Cubit only, never to repositories or Supabase.
- One use case = one action. Dependencies point inward (presentation -> domain <- data).

## State management
- Use Cubit for simple state (toggle, form, one-step load).
- Use Bloc (events) when there are several triggers, streams, retries or complex transitions.
- States: Equatable, immutable, with loading / success / empty / failure. Always handle all.
- Register blocs with @injectable (factory); services and repositories with @lazySingleton.
- Provide blocs with BlocProvider(create: (_) => getIt<...>()).

## Localization
- No hardcoded user-facing string. Add every key to BOTH app_en.arb and app_ne.arb (Nepali in Devanagari).
- Use `context.l10n` (extension on AppLocalizations).
- LocaleCubit switches English / नेपाली instantly and saves the choice.
- Backend errors are codes (e.g. request_full, not_allowed, phone_required); map code -> localized text.

## UI
- Match the Stitch screen and DESIGN.md. Colors, text styles and spacing come from the theme; no raw hex in widgets.
- Light and dark mode. Use screenutil for sizes. Minimum touch target 48.
- Every data screen has loading, empty, error and offline states.

## Security and privacy
- RLS is on every table; never bypass it from the app.
- Donor phone and exact location are never shown until a donor accepts (use get_contact).
- Never log tokens, emails, phones or locations.

## Quality
- After each change run: `dart run build_runner build -d`, `flutter gen-l10n`, `flutter analyze`, `flutter test`. All must pass.
- Add tests for each use case, bloc/cubit and repository you create.
- Do not edit generated files (`*.g.dart`, `*.config.dart`, generated l10n).

## Workflow
1. Work on ONE feature ID from PROGRESS.md at a time.
2. Show a short plan (and SQL, if any) and wait for my approval.
3. Build, run the quality commands, update PROGRESS.md (checkboxes + a Log line).
4. Never mark "Checked". Only the developer does that after testing on a phone.
5. Do not start another feature or change unrelated code.
