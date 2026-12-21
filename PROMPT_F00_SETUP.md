# F00 Setup Prompt: Blood Donor Finder

Copy everything inside the code block into your AI agent (run it inside the existing Flutter project folder).

```
You are a senior Flutter engineer. Set up the base of "Blood Donor Finder", a blood donor finder app for Nepal (Android and iOS). Do ONLY the setup (F00). Do not build feature screens.

The Flutter project ALREADY EXISTS (created with flutter create). Do not create a new project and do not rename the Dart package: read pubspec.yaml and use its existing package name in all imports. If the Android applicationId or iOS bundle id still starts with com.example, tell me (it must be changed before release) but do not change it without asking.

First read AGENTS.md and PROGRESS.md in the project root and follow them. If the Stitch MCP is connected, read design/DESIGN.md for colors and fonts; otherwise use primary #B3261E, secondary #C65D3B, accent #E8A33D, background #FFF8F2, and a dark theme with background #1A1210.

1. PACKAGES (latest stable, add with flutter pub add)
   runtime: flutter_bloc, equatable, get_it, injectable, go_router, flutter_screenutil, supabase_flutter, flutter_dotenv, intl, flutter_localizations (sdk), shared_preferences, fpdart, google_fonts
   dev: injectable_generator, build_runner, flutter_lints, bloc_test, mocktail, flutter_flavorizr

2. FLAVORS: dev and prod
   - Android productFlavors and iOS schemes/xcconfig.
   - Dev: app id suffix ".dev", display name "Blood Donor Finder Dev". Prod: display name "Blood Donor Finder".
   - Entry points lib/main_dev.dart and lib/main_prod.dart, both calling bootstrap(Flavor.xxx). Remove the default lib/main.dart.
   - Use flutter_flavorizr to generate the native setup, but do NOT keep the demo pages or extra main files it creates. If it is too intrusive, configure the flavors manually.
   - Add .vscode/launch.json with dev and prod configs.

3. ENV
   - Files .env.dev, .env.prod (git-ignored) and .env.example (committed), declared as assets.
   - core/config/app_env.dart (AppEnv) loads the file for the flavor, validates SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY, and fails with a clear message if missing.
   - Only these two keys. Never a secret or service_role key.
   - Update .gitignore.

4. SUPABASE
   - Initialize in bootstrap with Supabase.initialize using the installed version's parameter names (publishableKey if supported).
   - Register SupabaseClient in get_it through an injectable module.

5. DEPENDENCY INJECTION
   - get_it + injectable with @InjectableInit, environments dev/prod, configureDependencies(env).
   - Preresolve SharedPreferences. Generated file: app/di/injection.config.dart.

6. FOLDER STRUCTURE exactly as in AGENTS.md. Create empty feature skeletons (data/domain/presentation) for: splash, auth, profile, home, request, matching, notifications, history, settings, admin, each with a .gitkeep.

7. CORE
   - core/error: sealed Failure classes (network, auth, validation, server with an error code, unknown) and exceptions.
   - core/usecase: UseCase<T, Params> returning Either<Failure, T>.
   - A mapper from backend error codes (request_full, not_allowed, rate_limited, phone_required, must_be_18, account_suspended, request_closed, already_responded) to localization keys.

8. THEME
   - Light and dark ThemeData from the palette, Poppins headings, Inter body, Noto Sans Devanagari for Nepali, 16 radius cards, 48 minimum touch target.
   - ThemeCubit (system / light / dark), saved in SharedPreferences.

9. LOCALIZATION
   - l10n.yaml, lib/l10n/app_en.arb (template) and app_ne.arb (Nepali in Devanagari).
   - Keys for this setup: appName ("Blood Donor Finder" in both languages, or a Nepali transliteration if I approve it), language, english, nepali, theme, light, dark, system, flavor, supabaseHost, setupCheck, plus one key for each backend error code above.
   - LocaleCubit that switches instantly and saves the choice; context.l10n extension.

10. ROUTER
   - go_router in app/router with route names as constants. One route "/" to the setup check page.

11. SETUP CHECK PAGE (temporary, marked "remove in F01")
   - Shows flavor, Supabase host, a language switch (English / नेपाली) and a theme switch.

12. QUALITY
   - analysis_options.yaml with flutter_lints and a few strict rules (prefer_const, avoid_print, always_use_package_imports).
   - Tests: AppEnv validation, LocaleCubit (bloc_test), error-code mapper.
   - A short README with the run, build_runner and gen-l10n commands for both flavors.

Show your plan and the exact package names first and wait for my approval.
When done: run build_runner, gen-l10n, flutter analyze and flutter test, tick the F00 checklist in PROGRESS.md and add a Log line. Do not mark "Checked". Tell me how to test both flavors, and which values I must fill in .env.dev and .env.prod.
```
