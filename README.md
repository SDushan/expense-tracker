# Expense Tracker

A Flutter mobile module for logging daily expenses, categorizing spending, and viewing category summaries. Built with feature-first Clean Architecture, Riverpod state management, and a mock API backed by local persistence.

## Features

- View expenses sorted by date
- Add, edit, and delete expenses (amount, category, note, date)
- Filter expenses by category
- Spending summary with per-category totals
- Loading, empty, and error states
- Offline support via `SharedPreferences` local storage
- Client-side input validation

---

## Project Structure

```
expense_tracker/
├── lib/
│   ├── main.dart                          # App entry, SharedPreferences init
│   ├── app.dart                           # MaterialApp + router
│   ├── features/
│   │   ├── expenses/
│   │   │   ├── data/                      # Mock API service, repository impl
│   │   │   │   ├── mock_expense_service.dart
│   │   │   │   └── expense_repository.dart
│   │   │   ├── domain/                    # Models, interfaces, validation
│   │   │   │   ├── expense_model.dart
│   │   │   │   ├── expense_category.dart
│   │   │   │   ├── expense_amount_validation.dart
│   │   │   │   └── i_expense_repository.dart
│   │   │   └── presentation/              # Screens, widgets, providers
│   │   │       ├── screens/
│   │   │       ├── widgets/
│   │   │       └── providers/
│   │   └── summary/
│   │       ├── domain/
│   │       │   └── category_summary.dart
│   │       ├── presentation/
│   │       │   ├── summary_screen.dart
│   │       │   └── category_bar_chart.dart
│   │       └── providers/
│   │           └── summary_provider.dart
│   └── shared/
│       ├── router/app_router.dart         # GoRouter navigation
│       ├── theme/app_theme.dart
│       ├── utils/                         # Formatters, snackbar helpers
│       └── widgets/                       # Loading shimmer, error state
├── test/                                  # Unit & widget tests
├── android/                               # Android platform project
├── ios/                                   # iOS platform project
└── pubspec.yaml
```

Each feature owns its **data → domain → presentation** layers. Shared code (routing, theme, common widgets) lives under `lib/shared/`.

---

## Setup Instructions

### Prerequisites


| Tool                         | Version                         |
| ---------------------------- | ------------------------------- |
| Flutter SDK                  | 3.11+ (tested on 3.41.x stable) |
| Dart SDK                     | ^3.11.5                         |
| Xcode                        | 15+ (for iOS)                   |
| Android Studio / Android SDK | API 21+ (for Android)           |


### Install

1. **Clone the repository**
  ```bash
   git clone https://github.com/SDushan/expense-tracker.git
   cd expense_tracker
  ```
2. **Install Flutter dependencies**
  ```bash
   flutter pub get
  ```
3. **Verify your environment**
  ```bash
   flutter doctor
  ```
   Resolve any issues reported for the platform(s) you want to run.

---

## Run on iOS and Android

### iOS

1. Install CocoaPods dependencies:
  ```bash
   cd ios && pod install && cd ..
  ```
2. Open a simulator or connect a physical device, then run:
  ```bash
   flutter run -d ios
  ```
   Or open `ios/Runner.xcworkspace` in Xcode and run from there.

### Android

1. Start an Android emulator or connect a device with USB debugging enabled.
2. Run:
  ```bash
   flutter run -d android
  ```
---

## Dependencies & Architecture

### Key Dependencies


| Package                                      | Purpose                                 |
| -------------------------------------------- | --------------------------------------- |
| `flutter_riverpod`                           | State management & dependency injection |
| `riverpod_annotation` / `riverpod_generator` | Code generation for providers           |
| `go_router`                                  | Declarative navigation with bottom tabs |
| `shared_preferences`                         | Local persistence (offline storage)     |
| `intl`                                       | Date and currency formatting            |
| `uuid`                                       | Unique expense IDs                      |
| `equatable`                                  | Value equality for domain models        |
| `mocktail`                                   | Mocking in tests (dev)                  |
| `flutter_lints`                              | Static analysis (dev)                   |


### Architecture

The app follows **feature-first Clean Architecture**:

```
┌─────────────────────────────────────────────────────┐
│  Presentation (Screens, Widgets, Riverpod Providers)│
├─────────────────────────────────────────────────────┤
│  Domain (Models, Repository Interfaces, Validation) │
├─────────────────────────────────────────────────────┤
│  Data (Repository Impl, MockExpenseService)         │
└─────────────────────────────────────────────────────┘
```

**State management** — Riverpod providers wire dependencies and expose reactive state:

- `AsyncNotifierProvider` — async data (expense list, summary)
- `NotifierProvider` — sync UI state (category filter)
- `Provider` — repository and service injection

**Navigation** — `go_router` with a bottom navigation shell:


| Route       | Screen                    |
| ----------- | ------------------------- |
| `/`         | Expense list              |
| `/add`      | Add expense               |
| `/edit/:id` | Edit expense              |
| `/summary`  | Category spending summary |


**Data flow** — UI → Provider → Repository → `MockExpenseService` → `SharedPreferences`

**Validation** — Domain-level guards (`ExpenseAmountValidation`, `ExpenseCategory` enum) with reactive form feedback in the UI.

---

## API & Testing

### API Contract (Mock)

The app uses `MockExpenseService` instead of a real HTTP backend. It simulates network latency (~400 ms) and persists data locally under the key `mock_expenses_v1`.

#### Expense Model

```json
{
  "id": "string",
  "amount": "number",
  "currency": "string",
  "category": "food | transport | entertainment | shopping | bills | other",
  "note": "string | null",
  "date": "ISO-8601 date",
  "createdAt": "ISO-8601 datetime"
}
```

#### Category Summary Model

```json
{
  "category": "string",
  "total": "number",
  "count": "number",
  "percentage": "number"
}
```

#### Endpoints (simulated)


| Method   | Endpoint                                             | Description                  |
| -------- | ---------------------------------------------------- | ---------------------------- |
| `GET`    | `/api/expenses`                                      | Fetch all expenses           |
| `POST`   | `/api/expenses`                                      | Add a new expense            |
| `DELETE` | `/api/expenses/{id}`                                 | Delete an expense            |
| `GET`    | `/api/expenses?category={cat}&from={date}&to={date}` | Filter expenses              |
| `GET`    | `/api/expenses/summary`                              | Spending summary by category |


> **Note:** Filtering by category is applied client-side in the presentation layer. Date-range filtering is planned but not yet implemented in the UI.

### Testing

Run the full test suite:

```bash
flutter test
```

Run a specific test file:

```bash
flutter test test/expense_repository_test.dart
```

---

## Architecture Decision Records

Key design decisions are documented under [`docs/adr/`](docs/adr/):

| ADR | Decision | Status |
| --- | --- | --- |
| [ADR-001](docs/adr/ADR-001.md) | Feature-first Clean Architecture | Accepted |
| [ADR-002](docs/adr/ADR-002.md) | Riverpod (`AsyncNotifier`) for state management | Accepted |
| [ADR-003](docs/adr/ADR-003.md) | Client-side validation with domain guards | Accepted |
| [ADR-004](docs/adr/ADR-004.md) | Local persistence via `SharedPreferences` (mock API) | Accepted (Phase 1) |

---

## Known Limitations

- Multi-currency support is not implemented (USD only)
- Date-range filtering UI is not yet wired up
- Mock service replaces a real REST API — swap `MockExpenseService` for an HTTP client when integrating a backend

---

## AI Usage Disclosure

This project was built with assistance from **[Cursor](https://cursor.com)** (AI-assisted IDE). AI was used as a development aid; all output was reviewed, adapted, and validated by the author.

| Area | AI-assisted work |
| --- | --- |
| Architecture & structure | Feature-first layout, Riverpod patterns, ADRs |
| Implementation | Flutter screens, providers, mock API, validation |
| Tests | Unit and widget tests (`test/`) |
| Documentation | `README.md`, `docs/adr/` |

**Not delegated to AI:** final design choices, manual testing on devices, git history, and responsibility for the submitted codebase.

For architectural rationale, see [Architecture Decision Records](#architecture-decision-records) in `docs/adr/`. A full session log is in [`ai-transcript.md`](ai-transcript.md).

