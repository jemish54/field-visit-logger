# Field Visit Logger: works without signal

A field agent logs each shop visit on their phone, often with no signal.
Every visit is written to SQLite **first**. Syncing is a background side
channel that can fail, retry and resume without ever putting a saved visit at
risk.

## Run it

```sh
flutter pub get && flutter run      # Android or iOS device/simulator
flutter test                        # 9 tests, ~2 s, no device needed
```

- Needs Flutter **3.47+** (Dart 3.13+). It was built and tested on 3.50.0,
  which is pinned in `.fvmrc` for `fvm` users.
- Generated code (`*.g.dart`, `*.freezed.dart`) is committed, so there's no
  build step. After you change a model, table or provider, run
  `dart run build_runner build`.

### Try it in 60 seconds

The **Demo** bar at the top of Today's Visits simulates the network and the
server:

1. Tap **Online** so it shows **Offline**. Log two visits. They appear
   instantly as **Queued**, and the summary says they're saved on the phone.
2. Kill the app and reopen it. The visits are still there.
3. Tap **Offline** to go back online. The visits go **Syncing** and then
   **Synced**.
4. Turn on **Server errors** and log a visit. It shows **Retrying**, makes 3
   attempts with backoff (about 8 s in total), then shows **Tap to retry**.
   Turn the errors off and tap the visit (or **Retry all**).

## Architecture (2-minute tour)

```
lib/
├── main.dart / app.dart          ProviderScope → App (boots the SyncEngine)
├── core/
│   ├── result.dart               sealed Result<T> + NetworkFailure / ServerFailure
│   ├── clock.dart                injectable Clock + DST-safe local-day range
│   ├── db/app_database.dart      drift database + provider
│   └── theme.dart
└── features/visits/
    ├── domain/                   Visit (freezed), Outcome, SyncStatus, VisitApi contract
    ├── data/
    │   ├── visits_table.dart     drift table → rows map straight onto Visit
    │   ├── visit_repository.dart the single source of truth
    │   ├── fake_visit_api.dart   idempotent in-memory "server"
    │   └── sync_engine.dart      queue → upload → retry policy
    └── presentation/
        ├── providers.dart        the whole dependency graph, one file
        ├── today_visits_screen.dart
        ├── log_visit_screen.dart
        └── widgets/              VisitTile + SyncBadge, SimulationBar, outcome icons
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
| 3 failed attempts | The visit becomes `failed` and waits for a tap (or **Retry all**), which resets its budget. |
| App killed mid-upload | The row stays `syncing`. On the next launch it goes back to `pending` before the first pass. |
| Upload repeated | Harmless: the visit's client-generated UUID is the idempotency key, so the server stores it once. |

Overlapping triggers are coalesced into one extra pass, so a visit is never
uploaded twice at the same time.

## Why this stack

- **drift** (SQLite): typed schema and queries checked at compile time;
  `.watch()` streams make the list reactive for free; `NativeDatabase.memory()`
  gives fast, real-SQL tests. *vs `sqflite`:* sqflite is lighter and has no
  codegen, but you hand-write SQL strings and row mapping, there are no
  reactive queries (you'd re-query after every write and push state yourself),
  and tests need a device or an FFI shim. The cost of drift is a build step and
  generated code, mitigated here by committing it. Key-value stores
  (shared_preferences, Hive) were ruled out: they lack transactions and
  queries, which are what make the status updates and the today filter safe
  and simple.
- **hooks_riverpod + riverpod_generator**: the dependency graph
  (database → repository → API → engine) lives in one readable file and is
  overridable in tests without mocks. `HookConsumerWidget` keeps form state
  (controllers, selected outcome, validation) local with no `StatefulWidget`
  boilerplate.
- **freezed + json_serializable**: an immutable `Visit` with value equality
  (tests compare whole visits) and a JSON payload that is the server
  contract. Device-only fields (`syncStatus`, `attempts`, `lastError`) are
  excluded from it.
- **material_ui**: Flutter 3.47 moved Material out of the SDK into this
  official flutter.dev package. `package:flutter/material.dart` is deprecated.

## UX choices

I compared three flows for one-handed use in a shop doorway:

1. **List + full-screen form** *(chosen)*. Two clear screens; the big
   **Log visit** button is in thumb reach; saving is instant and returns to
   the list, where the new visit is on top with its sync state.
2. **Bottom-sheet form on the list.** Fewer transitions, but cramped once the
   keyboard is up with three fields, and the brief asks for two screens.
3. **Form-first app** (opens on Log Visit). Fastest to log, but it hides the
   one thing the agent worries about: *is my day's work safe?*

Details: large outcome chips instead of a dropdown (one tap, no precision
needed); a Save button pinned above the keyboard; validation only after the
first Save attempt; every status shown as **icon + word** (readable in
sunlight and without relying on colour); a summary line such as "4 visits ·
2 saved on phone, will sync when online"; and failed visits retry with a tap.

## Tests (`flutter test`)

| File | Covers |
|---|---|
| `visit_repository_test.dart` | A visit survives a real restart (file-backed DB); recovery from `syncing` to `pending`; the today filter at midnight edges |
| `sync_engine_test.dart` | Offline queue and reconnect; idempotent resend after a crash; 3 bounded attempts, then manual retry; a signal drop burns no attempt; backoff cap |
| `log_visit_flow_test.dart` | Full app: validation, logging offline (Queued), then reconnect (Synced); server errors, backoff retries and Tap to retry |

The fakes are plain Dart (`FakeVisitApi` and in-memory SQLite). There's no
mocking library.

## Trade-offs (deliberate, for a 60-minute scope)

- **Simulated connectivity.** The endpoint is a stub, so the device's real
  network state is irrelevant; a reviewer toggle is more testable. In
  production, `networkOnlineProvider` would be fed by `connectivity_plus` plus
  a reachability check, and nothing else would change.
- **Fake server in memory.** It resets on restart. Visits already marked
  `synced` stay synced locally, which is fine for a demo.
- **Retry passes cover the whole queue.** A new save during an outage can
  bring a retry forward. That's simpler than per-visit `nextAttemptAt`
  scheduling, and the attempt cap still bounds the load.
- **"Today" is fixed when the screen first builds.** If the app stays open
  past midnight, the list keeps showing the earlier day until it is rebuilt.
- **Timestamps are stored at second precision** (drift's default). Ties are
  ordered by insertion order.
- **No edit or delete.** Nothing in the brief needs them, and they complicate
  sync (they'd need tombstones and a version per visit).

## What I'd do next

1. Use real connectivity (`connectivity_plus`) and an HTTP client behind
   `VisitApi`, with request timeouts, and treat 4xx responses as permanent
   failures rather than retrying them.
2. Use OS background sync (WorkManager / BGTaskScheduler) so the queue
   drains even when the app isn't open.
3. Schedule retries per visit with `nextAttemptAt` and jitter, and refresh
   the day at midnight or on resume.
4. Suggest recent shops in the shop-name field (agents revisit the same
   shops), and capture GPS and a photo per visit.
5. Add drift schema migrations with `drift_dev schema` tests before the
   first schema change ships.
6. Add an integration test on a device (`integration_test`) that kills and
   relaunches the app.
