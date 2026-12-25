# ReadStreak (SDG 4 - Quality Education)

Kids' reading tracker for parents. Flutter + SQLite (sqflite).
Course: ISB26603 Mobile and Ubiquitous Computing.

## 1. Run the project

### Option A - Chrome / web (no emulator needed)

```bash
flutter pub get
dart run sqflite_common_ffi_web:setup     # one time: adds sqlite3.wasm + worker file into web/
flutter run -d chrome --web-port 5000
```

- Keep the same `--web-port` every time: the web database is stored per address, so a different port = empty database.
- Clearing the browser's site data resets the database.
- For phone-size screenshots and the demo video: press F12, then the device toolbar (Ctrl+Shift+M) and choose a phone.
- Phone notifications do not exist on web. The daily reminder shows as a banner on the parent home screen
  (reminder on + reminder time passed + nothing logged today).

### Option B - Android phone / emulator

Android notification setup (Gradle desugaring + manifest permissions) is already applied.

```bash
flutter pub get
flutter run
```

Real notifications only fire on Android. If the notification plugin version changes, check its README.

## 2. Test accounts

| Role   | Username | Password |
|--------|----------|----------|
| Admin  | `admin`  | `admin123` (seeded in `database_helper.dart`) |
| Parent | register in the app | min 6 characters |

Reset the database: uninstall the app (or clear its storage).

## 3. Folder structure

```
lib/
  main.dart                  start-up (DB, notifications, settings)
  app.dart                   MaterialApp, theme, language rebuild
  core/
    app_strings.dart         English + Bahasa Malaysia text  -> AppStrings.t('key')
    reading_stats.dart       weekly minutes, streak, level, badge calculations
    auth_utils.dart          password hashing
    date_helper.dart, session.dart, ui_helpers.dart (snackbar, confirm, logout)
  data/
    database_helper.dart     creates the 4 tables + seeds admin and sample books
    models/                  AppUser, Child, Book, ReadingLog
    repositories/            user, child, book, log, admin (all SQL lives here)
  services/                  notification_service.dart, settings_service.dart
  screens/
    info_screen.dart, login_screen.dart, register_screen.dart
    parent/  parent_home, add_child, log_reading, progress, settings
    admin/   admin_dashboard, admin_logs, admin_children, admin_books
test/reading_stats_test.dart unit tests for the calculations
```

## 4. Database (SQLite)

`users (1) --< children (1) --< reading_logs >-- (1) books`

| Table | Columns |
|---|---|
| users | id PK, username UNIQUE, password_hash, full_name, role (`parent`/`admin`), created_at |
| children | id PK, user_id FK->users, nickname, age, created_at |
| books | id PK, title, author, min_age, max_age |
| reading_logs | id PK, child_id FK->children, book_id FK->books (nullable), minutes, log_date, notes, created_at |

Deleting a user deletes their children, deleting a child deletes its logs (CASCADE).
Deleting a book keeps the logs (book_id becomes NULL).

### CRUD mapping (for the report)

| | Create | Read | Update | Delete |
|---|---|---|---|---|
| Parent account | Register | Login | - | - |
| Child | Add child | Parent home list | Edit child | Delete child |
| Reading log | Log reading | Progress history | Edit log | Delete log |
| Book | Admin add book | Admin list / recommendations | Admin edit | Admin delete |
| All data | - | Admin logs / children lists | Admin edit dialogs | Admin delete |

## 5. Screens and flow

User: Info -> Register / Login -> Parent home (children) -> Add/Edit child, Log reading, Progress (calculation + result), Settings (language + reminder) -> Logout
Admin: Login -> Dashboard (stats, chart, CSV) -> Manage logs / children / books (view, update, delete, add book) -> Logout

## 6. Rubric checklist

- User page: info, input, calculation, result + advanced feature (daily reminder notification)
- Admin page: login, view, update, delete, logout + advanced feature (statistics chart and CSV report)
- Database: 4 related tables, all 4 CRUD operations
- Creativity: bilingual (EN/BM), reward badges, age-based book recommendations, privacy (nickname only)

## 7. Your UI to-do

Every screen is functional but plain. Look for `TODO(UI)` and the `Text(...)` blocks on the
Progress and Admin dashboard screens: restyle them as cards, add the logo/illustrations,
colours and fonts. Keep the `AppStrings.t('...')` calls so the language switch keeps working.
Add the error and success screenshots (wrong login, validation errors, saved, deleted) to the report.
