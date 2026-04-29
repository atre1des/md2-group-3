# 📱 UniRate — University & Professor Rating Platform

> Mobile Development II · Spring 2026 · Group 3 · ISE MNU

---

## 👥 Team Member Roles

**Abildinova Damira — Architect / Tech Lead**
- Designed overall application architecture (feature-first clean architecture)
- Implemented dependency injection (Riverpod / get_it)
- Set up CI/CD pipeline (GitHub Actions)
- Contributed to core modules (networking, error handling)

**Nakypbek Aigerim — Backend / Data Engineer / Tech Lead**
- Designed Firestore database schema and security rules
- Implemented Firebase integration (Auth, Firestore)
- Built repository implementations and data layer
- Integrated REST APIs using Dio

**Baltabaev Inayat — UI/UX Engineer**
- Developed shared UI components and styling
- Contributed to dark/light theme implementation
- Participated in testing and debugging sessions

**Amangeldy Damir — Testing & Documentation Support**
- Wrote unit and widget test cases
- Maintained project documentation and README
- Verified feature behaviour across test scenarios

**Kairbekov Amirlan — General Support**
- Participated in discussions and testing
- Double-checked all code
- Went over all the documentation

---

## 🧩 Problem Statement

Students in Kazakhstan and Central Asia lack access to a reliable, centralized platform for reviewing universities and professors. Existing solutions like RateMyProfessors are region-limited and unavailable in most CIS countries. As a result, students make critical academic decisions without transparent peer feedback.

**UniRate** solves this by combining public university data APIs, real-time Firebase-powered reviews, and geolocation-based discovery into a single production-grade Flutter application.

---

## 💡 App Concept

UniRate allows students to:
- Discover universities worldwide via the Hipolabs API, with an extended curated list for Kazakhstan
- Find nearby institutions on an interactive map using OpenStreetMap + OpenCage Geocoder
- Browse and add professors, submit star ratings and written reviews
- View real-time aggregated ratings updated live via Firestore streams
- Use the app offline — cached data is available without internet

---

## 🏗️ Architecture

The app follows **Clean Architecture** with a strict **feature-first** folder structure.

```
lib/
├── core/               # Shared infrastructure
│   ├── error/          # Failures + Exceptions (domain-level)
│   ├── network/        # DioClient + interceptors (auth, logging, error)
│   ├── router/         # go_router config + route guards
│   ├── storage/        # HiveService + SecureStorage
│   ├── theme/          # AppColors, AppTheme, AppTypography
│   └── utils/          # Validators, Extensions
├── features/
│   ├── auth/           # Login, Register, Google Sign-In
│   ├── universities/   # Hipolabs API + Hive cache
│   ├── teachers/       # Firestore real-time stream, filter/sort
│   ├── reviews/        # Submit & list reviews, optimistic update
│   ├── map/            # OpenStreetMap + OpenCage geolocation
│   └── profile/        # User profile, review history
└── shared/
    ├── screens/        # HomeShell (bottom nav), NotFoundScreen
    └── widgets/        # Reusable widget library (10 widgets)
```

### Layer responsibilities

```
Presentation  →  Riverpod providers + Flutter widgets
Domain        →  Entities, Repository interfaces, Use Cases
Data          →  Firebase / REST datasources, Hive cache, Models
```

---

## 🔷 SOLID Principles Applied

### S — Single Responsibility Principle
`AuthRemoteDataSource` handles only Firebase Auth operations. Token storage is exclusively the responsibility of `SecureStorage`. These two classes never cross into each other's domain.

### D — Dependency Inversion Principle
`UniversitiesRepositoryImpl` depends on the abstract `UniversitiesRepository` interface defined in the domain layer — not on any concrete Firebase or Dio class. The presentation layer likewise depends only on the interface, never on the implementation directly.

### O — Open/Closed Principle
The `Failure` class hierarchy in `core/error/failures.dart` is open for extension (new failure types like `TimeoutFailure`, `ParseFailure`, `ServerFailure`) without modifying the base `Failure` class or any existing error-handling code.

---

## 🔌 APIs & Firebase Services

### REST APIs (via Dio)
| API | Purpose |
|---|---|
| [Hipolabs Universities API](http://universities.hipolabs.com) | Global university search by country/name |
| [OpenCage Geocoder API](https://opencagedata.com) | Reverse geocoding for map-based discovery |

### Firebase Services
| Service | Usage |
|---|---|
| Firebase Auth | Email/Password + Google Sign-In, password reset, account deletion |
| Cloud Firestore | Primary database — teachers, reviews, user profiles (real-time streams) |
| Firebase Storage | User profile photo uploads |
| Firebase Remote Config | Feature flags (e.g. enable/disable quote widget) |
| Firebase Cloud Messaging | Push notifications for new reviews on followed teachers |

---

## 🚦 Navigation

Configured with `go_router`:
- **ShellRoute** wraps the main bottom navigation (Universities, Map, Rate, Profile)
- **Auth redirect guard** — unauthenticated users are redirected to `/login` with deep-link preservation
- **Parameterised nested routes** — `/teachers/:id` and `/teachers/:id/review` with type-safe `pathParameters`
- **Custom 404 screen** — `NotFoundScreen` rendered via `errorBuilder`

---

## 📦 State Management

All state managed exclusively with **Riverpod**. No `setState()` in business logic.

Key patterns used:
- `StreamProvider` — real-time Firestore teacher and review streams
- `StateNotifierProvider` — `AuthNotifier`, `TeacherFilterNotifier`, `AddTeacherNotifier`
- **Cache-then-network** — `UniversitiesRepositoryImpl._fetchWithCache()` returns stale Hive data immediately while fetching fresh API data in the background
- **Optimistic UI** — review submission updates local state before Firestore confirms the write
- **Filter & sort state** — teacher list uses `autoDispose.family` with a dedicated `TeacherFilterNotifier`

Every async operation exposes four distinct UI states: `loading`, `error`, `empty`, `data` via `AsyncValue.when()`.

---

## 🔐 Authentication & Security

- Firebase Auth with **Email/Password** and **Google Sign-In**
- Tokens stored exclusively in `flutter_secure_storage` with `AndroidOptions(encryptedSharedPreferences: true)`
- Auth token auto-refresh handled transparently in `AuthInterceptor` (Dio interceptor)
- **No secrets committed** — `google-services.json`, `firebase_options.dart`, and `app_config.dart` are all in `.gitignore`; API keys are seeded into secure storage at first launch from a compile-time `--dart-define`
- Account deletion cleans up all user Firestore documents before calling `FirebaseAuth.deleteUser()`

---

## 🔥 Firestore

- Security rules enforce per-user data isolation (`firestore.rules` in repo root)
- **2 real-time streams** driving live UI: `teachersStreamProvider` and `reviewsStreamProvider`
- Batch writes used for atomic review submission + teacher rating update
- Compound query: reviews filtered by `teacherId` + ordered by `createdAt` with composite index (`firestore.indexes.json`)

---

## 📶 Offline-First

- **Firestore offline persistence** enabled — core read features work in airplane mode
- **Hive cache** for REST API data (`universities` feature) via `UniversitiesLocalDataSource`
- `ConnectivityBanner` widget (using `connectivity_plus`) appears and auto-dismisses based on network state
- `cached_network_image` used for all network images — no unbounded lists

---

## ⚡ Performance — Flutter DevTools

### Issue 1 — Excessive widget rebuilds in TeachersScreen
**Before:** The entire `TeachersScreen` rebuilt on every keystroke in the search field because filter state and the teacher list were watched in the same widget scope.

**After:** Extracted `TeacherFilterNotifier` into a separate `StateNotifierProvider`. The list widget now watches only `filteredTeachersProvider` and rebuilds independently from the search field. Rebuild count in the Widget Rebuild panel dropped from ~40 rebuilds/s to ~4.

### Issue 2 — Unoptimised image loading in teacher list
**Before:** `Image.network()` used directly in `ReviewCard` — images reloaded on every scroll, causing jank (frame render time ~22ms).

**After:** Replaced with `CachedNetworkImage` with a `shimmer` placeholder. Frame render time dropped to ~8ms. Memory allocation for image buffers reduced by ~60% as measured in the Memory tab.

---

## 🎨 UI/UX

- **Design system** — named color tokens (`AppColors`), text theme (`AppTypography`), spacing scale, all in `core/theme/`
- **Dark mode** — full `ThemeData.dark()` support, zero hardcoded colors in the widget tree
- **Animations:**
  1. `AnimatedFadeSlide` — list item enter/exit animation on teachers and reviews lists
  2. Hero transition — professor avatar animates between list card and detail screen
  3. Shimmer skeleton — loading placeholder on university and teacher list items
- **Responsive layout** — adapts between phone portrait, landscape, and tablet breakpoints via `LayoutBuilder`
- **Accessibility** — semantic labels on all interactive elements, minimum 48×48dp touch targets, contrast verified

### Shared Widget Library (10 widgets)
`AppButton` · `AppTextField` · `AppAvatar` · `AppEmpty` · `AppError` · `AppLoading` · `ConnectivityBanner` · `RatingBarDisplay` · `AnimatedFadeSlide` · `SemesterPicker`

---

## 🧪 Testing

```bash
# Run all unit + widget tests with coverage
flutter test --coverage

# Run integration tests (requires connected device or emulator)
flutter test integration_test/
```

| Type | Count | Files |
|---|---|---|
| Unit tests | 12 | `validators_test`, `extensions_test`, `review_model_test`, `university_model_test`, `teacher_model_test`, `auth_repository_test`, `universities_repository_test` |
| Widget tests | 5 | `app_button_test`, `app_text_field_test`, `app_error_test`, `app_empty_test`, `rating_bar_display_test` |
| Integration tests | 2 | `auth_flow_test`, `universities_search_test` |
| **Total** | **19** | |

Domain layer coverage: ≥ 60% (see `coverage/lcov.info`)

---

## ⚙️ CI/CD — GitHub Actions

Two jobs defined in `.github/workflows/ci.yml`:

**`analyze-and-test`** — runs on every pull request:
1. `flutter pub get`
2. `flutter pub run build_runner build`
3. `flutter analyze --fatal-infos`
4. `dart format --set-exit-if-changed`
5. `flutter test --coverage`
6. Upload coverage to Codecov

**`build-android`** — runs on merge to `main` / `master`:
1. `flutter build apk --release`
2. Upload APK as GitHub Actions artifact

---

## 🚀 Setup Instructions

### Prerequisites
- Flutter 3.22.x (stable channel)
- Android Studio or VS Code with Flutter plugin
- Firebase project config files (obtain from team via Canvas — do not commit)

### Steps

```bash
# 1. Clone the repo
git clone https://github.com/your-org/md2-group-3.git
cd md2-group-3

# 2. Install dependencies
flutter pub get

# 3. Run code generation
flutter pub run build_runner build --delete-conflicting-outputs

# 4. Add Firebase config (obtain from team — do NOT commit to git)
#    Place firebase_options.dart → lib/
#    Place google-services.json → android/app/

# 5. Run the app
flutter run --dart-define=OPEN_CAGE_API_KEY=your_key_here
```

> **Note:** The app runs without the OpenCage key, but map geocoding will be disabled.

---

## ⚠️ Known Limitations

- **Google Sign-In on emulator** may fail — test on a physical device or an emulator with Google Play Services configured
- **Map performance on low-end devices** — OpenStreetMap tile loading can be slow on devices with <2GB RAM
- **No teacher photo upload** — avatars generated from initials; Cloud Storage is integrated but upload UI is not yet wired
- **FCM notifications on iOS** — not tested; Android only during development
