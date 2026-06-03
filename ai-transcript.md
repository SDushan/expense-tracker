# AI Development Transcript — Expense Tracker

## AI Usage Disclosure

This project was built with assistance from **[Cursor](https://cursor.com)** (AI-assisted IDE). AI was used as a development aid; all output was reviewed, adapted, and validated by the author.

| Area | AI-assisted work |
| --- | --- |
| Architecture & structure | Feature-first layout, Riverpod patterns, ADRs |
| Implementation | Flutter screens, providers, mock API, validation |
| Tests | Unit and widget tests (`test/`) |
| Documentation | `README.md`, `docs/adr/`, this transcript |

**Not delegated to AI:** final design choices, manual testing on devices, git history, and responsibility for the submitted codebase.

For architectural rationale, see [Architecture Decision Records](docs/adr/) and `README.md`.

---

## Session Summary

The following work was completed with Cursor AI assistance across development sessions.

### 1. Architecture validation

- Reviewed feature-first folder structure (`lib/features/`, `lib/shared/`).
- Confirmed `ProviderScope` wiring in `main.dart` with `sharedPreferencesProvider` override.
- Validated Riverpod `AsyncNotifier` pattern for list, detail, actions, and summaries.

### 2. Mock API implementation (no backend)

Implemented `MockExpenseService` and domain models aligned to the API contract:

**Expense**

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

**Category summary**

```json
{
  "category": "string",
  "total": "number",
  "count": "number",
  "percentage": "number"
}
```

- Persistence via `SharedPreferences` key `mock_expenses_v1`.
- Simulated ~400 ms latency (overridable in tests).

### 3. UI and UX enhancements

- Add/edit expense form with amount validation (numbers only, max `999,999.99`, two decimal places).
- Read-only currency field (USD).
- Green success and red error snackbars (`AppSnackbar`).
- Swipe-to-delete on expense list with confirmation dialog.

### 4. Unit tests

- Expanded test suite to **62 tests** across mock service, repository, providers, models, validation, formatters, and widget smoke tests.
- Added `test/helpers/provider_container_helper.dart` for provider testing.
- Extracted `ExpenseAmountValidation` for testable form rules.

### 5. Documentation

- Updated `README.md` (setup, structure, API, testing, ADR index).
- Added and edited `docs/adr/ADR-001.md` through `ADR-004.md` (grammar, formatting, alignment with implementation).
- Added AI usage disclosure (also mirrored in this file).

---

## Key Files Touched (AI-assisted)

| Path | Purpose |
| --- | --- |
| `lib/main.dart` | `ProviderScope`, prefs init |
| `lib/app.dart` | `MaterialApp.router` |
| `lib/features/expenses/**` | Domain, data, presentation |
| `lib/features/summary/**` | Summary screen, providers |
| `lib/shared/**` | Router, theme, snackbar, widgets |
| `test/**` | Unit and widget tests |
| `docs/adr/*.md` | Architecture decision records |
| `README.md` | Project documentation |

---

## Author Attestation

I confirm that I reviewed AI-generated code and documentation, ran `flutter analyze` and `flutter test`, and take responsibility for the final submission.
