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

## Admin web

Run the separate admin web entry point:

```sh
flutter run -d chrome -t lib/main_admin.dart --dart-define=APP_ENV=dev
```

Build for production:

```sh
flutter build web -t lib/main_admin.dart --release --dart-define=APP_ENV=prod
```

Upload the generated `build/web` directory to a private static host. Configure
the host to serve `robots.txt` and keep the admin address unpublished. Enable
TOTP admin MFA in Supabase before launch.

### Admin web test checklist

1. Sign in with an admin email and verify the 6-digit email OTP and TOTP flow.
2. Confirm non-admin accounts see “You do not have access to this area.”
3. Verify dashboard numbers against Supabase.
4. Test Unverified/Verified/All donor filters, search, pagination, and user details.
5. Verify a donor, suspend and unsuspend a user, and inspect the audit log.
6. Open a report, mark it reviewed or dismissed, reopen it, and confirm the new status.
7. Confirm mobile suspended users can only reach the suspended-account/delete-account flow.
8. Wait 30 minutes in the admin web or temporarily lower the idle timeout constant.
9. Test narrow-width, wide-width, light-mode, and dark-mode layouts.

## 📱 Screenshots

<p align="center">
  <em>App walkthrough — from onboarding to home screen</em>
</p>

<table align="center">
  <tr>
    <th>🚀 Onboarding</th>
    <th>🌐 Language Selection</th>
    <th>🩸 Blood Donor Profile</th>
  </tr>
  <tr>
    <td align="center"><img src="https://github.com/user-attachments/assets/f71d9d26-b36d-4b79-bb61-7f714d5d894f" width="240" alt="Onboarding screen"/></td>
    <td align="center"><img src="https://github.com/user-attachments/assets/feedda4c-f74e-4df2-8cc5-5f0eb6c61873" width="240" alt="Language selection screen"/></td>
    <td align="center"><img src="https://github.com/user-attachments/assets/c7c4f737-1fbf-4950-9620-894f2d3feadf" width="240" alt="Blood donor profile screen"/></td>
  </tr>
  <tr>
    <th>👤 Donor Profile</th>
    <th>🏠 Home Screen</th>
    <th>📋 Blood Donor Details</th>
  </tr>
  <tr>
    <td align="center"><img src="https://github.com/user-attachments/assets/d1f75ac1-433d-4d70-9eb2-e85df7b69ef5" width="240" alt="Donor profile screen"/></td>
    <td align="center"><img src="https://github.com/user-attachments/assets/fa9b3c34-c288-440a-b4cc-8307583d795e" width="240" alt="Home screen"/></td>
    <td align="center"><img src="https://github.com/user-attachments/assets/8e1c1297-59f9-4fe0-9597-32522f6fdf44" width="240" alt="Blood donor details screen"/></td>
  </tr>
</table>
