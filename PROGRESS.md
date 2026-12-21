# Progress

Columns: UI = matches Stitch, Data = Supabase connected, L10n = en + ne, Checked = tested by me on a real phone.
Use ✅ done, 🟡 in progress, ⬜ not started, — not needed.

| ID | Feature | Stitch screen | UI | Data | L10n | Checked | Notes |
|----|---------|---------------|----|------|------|---------|-------|
| F00 | Setup: flavors, env, DI, theme, router, l10n | — | ✅ | ⬜ | ✅ | ⬜ | |
| F01 | Splash, language, onboarding | 01–03 | ✅ | — | ✅ | ⬜ | Stitch-matched UI, illustrations, theme/language toggles |
| F02 | Email OTP login + phone save | 04–06 | ✅ | ✅ | ✅ | ⬜ | Email OTP, 6-digit verify, complete profile (name + +977 phone), logout placeholder; dev-only dummy auth (debug) for UI testing; 168 tests pass |
| F03 | Donor profile setup and edit | 16. Profile & Edit, 06. Profile Setup | ✅ | ✅ | ✅ | ⬜ | 6-step registration, profile view + availability toggle, edit form, 77 districts, location permission/GPS states, dev in-memory dummy donor profile; location fallback + auto district from reverse geocoding; 240 tests pass |
| F04 | Home and availability | 07. Home, 16. Profile & Edit | ✅ | ✅ | ✅ | ⬜ | Greeting, availability toggle, eligibility, own requests, nearby radius/filter + 10s refresh throttle, 4-tab shell, simple Profile tab, placeholders; dev-only dummy Home data (debug); 310 tests pass |
| F05 | Create and review request | | ⬜ | ⬜ | ⬜ | ⬜ | |
| F06 | Matching and searching | | ⬜ | ⬜ | ⬜ | ⬜ | |
| F07 | Request detail and status | | ⬜ | ⬜ | ⬜ | ⬜ | |
| F08 | Accept / decline and contact reveal | | ⬜ | ⬜ | ⬜ | ⬜ | |
| F09 | Push notifications and inbox | | ⬜ | ⬜ | ⬜ | ⬜ | |
| F10 | History and donation confirmation | | ⬜ | ⬜ | ⬜ | ⬜ | |
| F11 | Settings and delete account | | ⬜ | ⬜ | ⬜ | ⬜ | |
| F12 | Report and block | | ⬜ | ⬜ | ⬜ | ⬜ | |
| F13 | Admin (web) | | ⬜ | ⬜ | ⬜ | ⬜ | |

## F00 checklist
- [x] Packages added, build_runner works
- [x] Flavors dev + prod (Android and iOS)
- [x] .env.dev / .env.prod / .env.example, AppEnv
- [x] Supabase initialized per flavor
- [x] injectable + get_it configured
- [x] go_router with placeholder route
- [x] Theme (light/dark) + ThemeCubit
- [x] Localization en + ne + LocaleCubit (saved)
- [x] Core: Failure, UseCase, error-code mapper
- [x] Setup check page works on both flavors (remove in F01)
- [x] analyze and test pass

## Log
2026-12-19, F00, Configured dev/prod flavors for Android and iOS (app id com.blooddonorfinder.app, dev suffix .dev), removed default main.dart/widget_test.dart, removed APP_ENV from env files, switched Supabase init to publishableKey, generated injection.config.dart, dev APK build works, analyze + tests pass. Left: fill real SUPABASE_URL/SUPABASE_PUBLISHABLE_KEY in .env.dev/.env.prod, test both flavors on device.
2026-12-20, F01, Rebuilt Splash/Language/Onboarding UI to match Stitch screens 01–03 (logo mark, theme + language toggles, language cards, progress dots, Back/Next/Get started, 3 extracted onboarding illustrations in assets/images), added/updated en + ne ARB copy, fixed stale DI + AuthException import, removed unused test import, ran build_runner + gen-l10n + analyze + test (47 passing). Setup check page already removed from F00. Left: developer device check (light/dark, en/ne, large font).
2026-12-20, F02, Added email OTP auth domain/data/cubits (send/verify code, session + profile repositories, route guard + session-driven redirects), email sign-in / OTP verification / minimal complete-profile pages styled from Stitch 04–06, en + ne strings, logout action on home placeholder, and tests (159 passing; analyze clean). Left: developer phone check (real OTP delivery, back navigation, keyboard, light/dark, en/ne) and confirm Supabase email OTP provider + templates are enabled.
2026-12-20, F02, Added dev-only dummy sign-in for debug builds of the dev flavor: any valid email + any 6-digit OTP signs in as an in-memory user, profile save is in-memory, and prod/real Supabase auth is untouched; added fake auth/profile/session tests (168 passing; analyze clean). Left: remove or keep behind dev-only gate once real Supabase email OTP templates are configured.
2026-12-20, F03, Implemented donor profile setup/edit: pure domain (validators, 77 districts, 5 use cases), Supabase RPC data source + repository + geolocator service, dev-only in-memory donor repository, 3 cubits, Stitch-based registration/profile/edit pages with home card and protected routes, en + ne strings, Android/iOS location permissions. Added domain/data/cubit tests and updated route guard + error mapper tests (238 passing; build_runner, gen-l10n, analyze clean). Left: developer device check (real Supabase auth + location permission flows, light/dark, en/ne, large font), review 77 district names, and iOS Info.plist location message is English-only (no InfoPlist.strings yet).
2026-12-20, F03, Fixed device location flow: added 20s low-accuracy GPS request with last-known-position fallback, reverse geocoding to auto-fill the district (place-name aliases for Kathmandu/Pokhara/Kavre/Nawalparasi/Rukum etc.), and INTERNET permission in the main Android manifest. Updated domain/cubit tests (240 passing; build_runner, gen-l10n, analyze clean). Left: developer device check of location + district auto-fill.
2026-12-21, F04, Implemented Home: pure domain compatibility table (64 pairs), eligibility/gap calculation, nearby filter and use cases; Supabase Home datasource/repository reusing nearby_requests RPC, own open requests (max 3), app_config donation gap, and display name; dev-only dummy Home repository for debug dev builds; Home/Nearby cubits with independent loading/empty/error/offline states, saved vs device location, permission/GPS states, radius 5/10/25/50 km, filters, compatibility badge, request details bottom sheet (no accept), 10s pull/foreground refresh throttle and single in-flight location request; Stitch-based Home, 4-tab AppShell, simple Profile tab (account info + logout + donor entry), placeholders for later tabs and notifications/new request; en + ne strings added; updated route guard; added domain/data/cubit tests (310 passing; build_runner, gen-l10n, analyze clean; dev debug APK built). Left: developer device check (real Supabase data, device location/settings, light/dark, en/ne, large font), F02 OTP email templates on Supabase, and F05 request creation flow.
