# Test report

Run on 30 December 2026 with Flutter 3.50.4 on Linux. `flutter analyze`: no issues.

| Test type | Count | Passed | Notes | Command |
|---|---|---|---|---|
| Unit | 157 | 157 | Validators, error mapping, stages, strategies, plans, AI parsing and retry, agent loop, CSV, dashboard | `flutter test test/unit` |
| Widget | 16 | 16 | Login and partner form validation, board, stage menu, empty and error states, AI draft buttons, plan limit, delete confirmation, calendar follow-up dates, dashboard sections | `flutter test test/widget` |
| Integration | 61 | 61 | Use cases with repositories on an in-memory Firestore: auth, partners, agent, messaging, MOU templates and watermark, document upload, demo data | `flutter test test/integration` |
| System (E2E) | 1 | 1 | Whole journey through the real UI with fake Firebase and AI. Run headless | `flutter test test/system` |
| Responsiveness | 8 | 8 | All screens at 360x640, 411x891 and 800x1280, 1.5x text, and tablet two-pane, without overflow | `flutter test test/responsiveness` |
| Reliability | 12 | 12 | AI timeout, quota, bad output, crash, offline, failing stream, cache fallback, offline writes | `flutter test test/reliability` |
| Security | 7 | 7 | The real rules files on the Firestore and Storage emulators | See below |
| Performance | 6 | 6 | 2,000 partners. See below | `flutter test test/performance` |
| **Total** | **268** | **268** | | `flutter test` runs all except Security |

## Security

Needs Node 20 or newer and Java 21 or newer. No Firebase project is used.

```bash
cd test/security && npm ci && npm test
```

Checked: user B cannot read, list, write or delete data or files of user A;
signed-out visitors have no access; collection group queries and all other
paths are denied; uploads over 10 MB or of other file types are denied.

## Performance

Slowest of 20 runs with 2,000 partners, on the development machine and not on a phone.

| Operation | Time | Limit |
|---|---|---|
| Text search | 3.0 ms | 500 ms |
| Search with all filters | 0.2 ms | 500 ms |
| Dashboard statistics | 2.4 ms | 500 ms |
| Encoding and decoding all partners | 22.4 ms | 500 ms |
| Typing a search until the new frame (one run) | 171 ms | 500 ms |

The list builds only visible cards (`ListView.builder`) and grows by 30. The
timeline loads 30 interactions at a time from Firestore. The index it needs is
in `firestore.indexes.json`.

## Defects found by testing

| Found by | Defect | Fix |
|---|---|---|
| Responsiveness | The calendar header crashed: it needed a legacy Material parent | Own header with month buttons |
| Performance | One long scroll loaded several pages at once | At most one page per frame |
| Visual review | Overdue partners read "Next follow-up: 26 days ago" | "Overdue by 26 days" |

## Not tested yet

- A real Firebase project and real Gemini answers. This needs `flutterfire configure`.
- A physical phone. With one connected, run the same end-to-end journey:

```bash
flutter test integration_test
```
