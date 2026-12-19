# Field Visit Logger: works without signal

A field agent logs each shop visit on their phone, often with no signal.
Every visit is written to SQLite **first**. Syncing is a background side
channel that can fail, retry and resume without ever putting a saved visit at
risk.

**▶ [Watch the 90-second walkthrough](docs/demo.mp4)**: one unedited take on an
iPhone simulator covering everything in the brief.

## Run it

```sh
flutter run      # Android or iOS device/simulator (runs `pub get` itself)
flutter test     # 11 tests, ~2 s, no device needed
```

- Needs Flutter **3.50+**, the current stable. It's pinned in `.fvmrc` for
  `fvm` users.
- Generated code (`*.g.dart`, `*.freezed.dart`) is committed, so there's no
  build step. After you change a model, table or provider, run
  `dart run build_runner build`.

### Try it

The **TEST** strip at the top of Today's Visits simulates the network and the
server:

1. Switch **Signal** off. Log two visits (add a shop-front photo to one).
   They appear instantly marked **✓ On phone**, and the header says
   "2 waiting for signal".
2. Kill the app and reopen it. The visits are still there. (Signal starts on
   again at launch, so they send right away.)
3. Or switch **Signal** back on without restarting. The visits go
   **Sending**, then **✓✓ Sent**.
4. Turn on **Server errors** and log a visit. It shows **Retrying**, makes 3
   attempts with backoff (about 8 s in total), then shows
   **Not sent · Tap to retry**. Turn the errors off and tap the visit (or
   **Retry** in the header).

## The brief, and where it lives

| Brief | Where |
|---|---|
| Two screens: today's visits, and a form (shop, outcome, note) | `today_visits_screen.dart`, `log_visit_screen.dart` |
| Saved on the phone, still there after a restart | `visit_repository.dart` (SQLite via drift); tested against a real file |
| Each visit shows whether it synced; fake endpoint; retry on failure | `SyncTicks` on every stop; `fake_visit_api.dart`; `sync_engine.dart` |
| *Stretch:* shop-front photo | `photo_store.dart`, `photo_field.dart` |
| *Stretch:* a test for sync and retry | `test/sync_engine_test.dart` (6 tests) |
| *Stretch:* screen recording linked from the README | [`docs/demo.mp4`](docs/demo.mp4) |

## Architecture (2-minute tour)

```
lib/
├── main.dart / app.dart          ProviderScope → App (boots the SyncEngine)
├── core/
│   ├── result.dart               sealed Result<T> + NetworkFailure / ServerFailure
│   ├── clock.dart                injectable Clock + DST-safe local-day range
│   ├── db/app_database.dart      drift database, schema v2 + migration
│   └── theme.dart                ink-on-paper palette, light + dark
└── features/visits/
    ├── domain/                   Visit (freezed), Outcome, SyncStatus, VisitApi contract
    ├── data/
    │   ├── visits_table.dart     drift table → rows map straight onto Visit
    │   ├── visit_repository.dart the single source of truth
    │   ├── photo_store.dart      durable photo files, relative paths
    │   ├── fake_visit_api.dart   idempotent in-memory "server"
    │   └── sync_engine.dart      queue → upload → retry policy
    └── presentation/
        ├── providers.dart        the whole dependency graph, one file
        ├── today_visits_screen.dart
        ├── log_visit_screen.dart
        └── widgets/              DayHeader, VisitStop, SyncTicks, PhotoField, TestBench
```

**Data flow.** The UI never waits on the network:

```
Log Visit ──add()──▶ SQLite (pending) ──watch()──▶ Today's Visits (re-renders)
                         ▲      │
                 status  │      │ queued()
                 updates │      ▼
                       SyncEngine ──upload(visit)──▶ VisitApi (FakeVisitApi)
                         ▲
   triggers: app start · after each save · reconnect · backoff timer · manual retry
```

The screen only ever renders a drift `.watch()` stream, and the sync engine
only ever writes `syncStatus`. Status changes show up on screen without any
extra state management.

### Sync rules

| Situation | What happens |
|---|---|
| Save tapped | Row inserted as `pending` before anything else. The form closes once the write commits (a few ms). |
| Offline | The engine doesn't try. Visits stay `pending` and no attempt is counted. |
| Signal drops mid-request | `NetworkFailure`: the visit goes back to `pending`, no attempt is counted, and the pass stops. |
| Back online | A pass starts automatically. |
| Server error | `attempts += 1`, and a follow-up pass runs after a backoff of 2 s, 4 s, 8 s and so on, capped at 30 s. |
| 3 failed attempts | The visit becomes `failed` and waits for a tap (or **Retry**), which resets its budget. |
| App killed mid-upload | The row stays `syncing`. On the next launch it goes back to `pending` before the first pass. |
| Upload repeated | Harmless: the visit's client-generated UUID is the idempotency key, so the server stores it once. |

Overlapping triggers are coalesced into one extra pass, so a visit is never
uploaded twice at the same time.

### Photos

The picker hands back a temporary file the OS may delete, so on save the
photo is copied into the app's documents folder **before** the visit row is
written. The database stores the path **relative** to that folder, because
iOS can move the app's container (changing absolute paths) when the app
updates. Photos are downsized at capture (1600 px, 70% quality) to stay light
on a weak connection. The fake server records the bytes it would receive; a
real API would take a multipart upload or a pre-signed URL. Adding the column
moved the schema to v2, with a drift migration that I ran against a
simulator holding real v1 data.

## Why this stack

- **drift** (SQLite): typed schema and queries checked at compile time;
  `.watch()` streams make the list reactive for free; `NativeDatabase.memory()`
  gives fast, real-SQL tests. *vs `sqflite`:* sqflite is lighter and has no
  codegen, but you hand-write SQL strings and row mapping, there are no
  reactive queries, and tests need a device or an FFI shim. Key-value stores
  (shared_preferences, Hive) lack the transactions and queries that make the
  status updates and the today filter safe and simple.
- **hooks_riverpod + riverpod_generator**: the dependency graph lives in one
  readable file and is overridable in tests without mocks. `HookConsumerWidget`
  keeps form state local with no `StatefulWidget` boilerplate.
- **freezed + json_serializable**: an immutable `Visit` with value equality
  and a JSON payload that is the server contract. Device-only fields
  (`syncStatus`, `attempts`, `lastError`, `photoFile`) are excluded from it.
- **material_ui**: Flutter 3.47 moved Material out of the SDK into this
  official flutter.dev package; `package:flutter/material.dart` is deprecated.

## Design

Built around the user: a rep walking a route of small shops, outdoors, with
one hand free and patchy signal. They have two questions all day: *is my
work safe?* and *how is my day going?*

- **The day is a route.** Visits are stops on a vertical line: time on the
  left, a marker coloured by outcome, the shop on the right. The empty state
  is the start of the line ("Your route starts here").
- **Chat-style ticks for sync.** ✓ means saved on this phone, ✓✓ means sent.
  Everyone already reads ticks this way from messaging apps. They always come
  with a word (*On phone, Sending, Sent, Retrying, Not sent*), so colour
  never carries meaning alone.
- **The header answers "how's my day?"** A big visit count, a bar split by
  outcome, and one plain-language status line, such as "2 waiting for signal"
  or "1 not sent", with Retry right there.
- **Built for sunlight.** Warm paper background, near-black ink and a black
  primary button. Outcome colours and sync colours come from separate hue
  families, so a result is never mistaken for an upload state. Dark mode
  mirrors it.
- **One-handed logging.** A full-width **Log a visit** button in the thumb
  zone; a modal form with a 2×2 grid of large outcome tiles; one-tap
  suggestions for shops visited before; Save pinned above the keyboard;
  haptics; validation only after the first Save attempt.
- **Tooling looks like tooling.** The network simulator is a compact
  **TEST** strip, visually separate from the app.

I also considered a bottom-sheet form (cramped with the keyboard up, and the
brief asks for two screens) and a form-first app (fast, but it hides the day
and its sync state).

## How I checked my work

- `flutter analyze` with strict casts, inference and raw types: no issues.
  `flutter test`: 11 tests (table below).
- I drove every scenario on an iPhone 17 simulator: offline logging, killing
  the app, reconnecting, server errors, manual retry, photos and dark mode.
  The walkthrough video is that run. The Android debug APK builds.
- What the checking caught, and what I fixed:
  - **A valid form could be rejected.** Save read validation results captured
    at the last build, so tapping Save in the same frame as picking an outcome
    failed. Found by the widget test; Save now reads the live values.
  - **The test strip overflowed by 160 px on a 390-pt phone.** Widget tests
    originally ran on an 800 px surface; switching them to phone size caught
    it.
  - **The outcome bar didn't render on a device.** A childless `ColoredBox`
    collapses to zero height in a `Row`. Found from simulator screenshots.
  - **The Android build failed on Flutter 3.50.** The project had been
    scaffolded by 3.41 (Gradle 8.14); I regenerated it from the 3.50
    template.
  - **The selected outcome was too faint for sunlight.** It now fills with its
    colour and shows a check.

| Test file | Covers |
|---|---|
| `visit_repository_test.dart` | A visit survives a real restart (file-backed DB); recovery from `syncing` to `pending`; the today filter at midnight edges; recent-shop suggestions |
| `sync_engine_test.dart` | Offline queue and reconnect; idempotent resend after a crash; 3 bounded attempts, then manual retry; a signal drop burns no attempt; backoff cap; a photo survives its temp file being deleted and uploads with its visit |
| `log_visit_flow_test.dart` | Full app at phone size: validation, logging offline (On phone), then signal returns (Sent); server errors, backoff retries and Tap to retry |

The fakes are plain Dart (`FakeVisitApi`, in-memory SQLite). There's no
mocking library.

## What I'd do differently

**Schedule retries per visit, persisted, from the start.** Today a failed
pass schedules one in-memory timer for the whole queue. That's simple and
bounded, but a new save during an outage pulls everyone's retry forward, and
the backoff state is lost on restart. A `nextAttemptAt` column (with jitter)
would make retry timing as durable as the visits themselves, and would let OS
background sync (WorkManager / BGTaskScheduler) wake up exactly when
something is due.

## Trade-offs

- **Simulated connectivity.** The endpoint is a stub, so the device's real
  network state is irrelevant; a reviewer toggle is more testable. In
  production, `networkOnlineProvider` would be fed by `connectivity_plus` plus
  a reachability check, and nothing else would change.
- **The fake server lives in memory** and resets on restart. Visits already
  marked `synced` stay synced locally.
- **"Today" is fixed when the screen first builds.** If the app stays open
  past midnight, the list keeps showing the earlier day until it is rebuilt.
- **No edit or delete.** Nothing in the brief needs them, and they complicate
  sync (tombstones, a version per visit).

## What I'd do next

1. A real HTTP client behind `VisitApi`, with request timeouts; treat 4xx
   responses as permanent failures instead of retrying them.
2. Per-visit retry scheduling and OS background sync (above).
3. Schema dumps and migration tests with `drift_dev schema`. The v1 → v2
   migration is verified on a simulator, not yet in CI.
4. GPS per visit, and a daily target ("6 of 12 shops") in the header.
5. An `integration_test` on a device that kills and relaunches the app.
