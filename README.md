# Field Visits: works without signal

A field agent logs every shop visit on their phone, often with no signal.
Each visit is saved to the phone **first**; syncing happens in the
background and can fail, retry and resume without putting a saved visit at
risk.

**▶ [Watch the 90-second demo](docs/demo.mp4)**: one unedited take on an
iPhone simulator covering everything in the brief.

## Run it

```sh
make          # boots an iOS simulator or Android emulator if none is running, then runs the app
make test     # 14 tests, about 2 s, no device needed
```

You need **Flutter 3.50+**. `make` uses [fvm](https://fvm.app) when it is
installed (the version is pinned in `.fvmrc`) and warns you if your Flutter
is too old. Without `make`, run `flutter run`. Generated code is committed,
so there is no build step. `make help` lists every command.

## Try it

The **TEST** strip at the top of the screen simulates the network and the
server.

1. **Lose signal.** Switch **Signal** off and log two visits, one with a
   shop-front photo. Each appears at once as **✓ On phone**, and the header
   says *2 waiting for signal*.
2. **Restart.** Kill the app and reopen it: the visits are still there.
3. **Get signal back.** Switch **Signal** on: **Sending**, then **✓✓ Sent**.
4. **Break the server.** Turn on **Server errors** and log a visit. It shows
   **Retrying**, makes 3 attempts over about 8 s, then shows
   **Not sent · Tap to retry**. Turn errors off and tap the visit.

## What's in it

| The brief | Where it lives |
|---|---|
| Today's visits, and a form (shop, outcome, note) | `today_visits_screen.dart`, `log_visit_screen.dart` |
| Saved on the phone, still there after a restart | SQLite via drift: `visit_repository.dart` |
| Each visit shows whether it synced; retry on failure | `sync_ticks.dart`, `sync_engine.dart`, `fake_visit_api.dart` |
| *Stretch:* shop-front photo | `photo_store.dart`, `photo_field.dart` |
| *Stretch:* a test for sync and retry | `test/sync_engine_test.dart` |
| *Stretch:* screen recording | [`docs/demo.mp4`](docs/demo.mp4) |

## How it works

```
Log a visit ──insert──▶ SQLite (pending) ──watch──▶ Today's visits
                           ▲       │
                    status │       │ queued
                           │       ▼
                         SyncEngine ──upload──▶ VisitApi (fake, idempotent)

  sync runs on: app start · each save · reconnect · backoff timer · tap to retry
```

The screen only renders a drift `watch()` stream, and the sync engine only
writes the sync fields. A status change therefore reaches the screen on its
own, with no extra state to keep in step.

| When | What happens |
|---|---|
| You tap Save | The visit is written as `pending` before anything else; the network never blocks saving. |
| No signal, or it drops mid-upload | The visit stays queued and no attempt is counted. Reconnecting sends it. |
| The server errors (or the client throws) | One attempt is counted; the next try comes after 2 s, then 4 s (doubling, capped at 30 s). |
| 3 failed attempts | The visit is marked *Not sent* until you tap it, which starts a fresh 3 attempts. |
| The app is killed mid-upload | On the next launch, the visit goes back to `pending` before syncing resumes. |
| A visit is sent twice | No duplicate: its client-made UUID is the server's key. |

Overlapping sync triggers merge into one extra pass, so a visit is never
uploaded twice at once.

**Photos.** The picker's file is temporary, so on save the photo is copied
into the app's documents folder *before* the visit is written. The database
stores a path relative to that folder, because iOS changes the absolute path
when the app updates. Adding the photo column moved the schema to v2, with a
drift migration.

```
lib/
├── core/              db, Result<T>, injectable clock, theme
└── features/visits/
    ├── domain/        Visit (freezed), Outcome, SyncStatus, VisitApi
    ├── data/          drift table, repository, sync engine, fake API, photo store
    └── presentation/  providers, the two screens, widgets
```

**Why this stack.** drift gives a typed SQLite schema, queries checked at
compile time, reactive `watch()` streams and fast in-memory tests. sqflite is
lighter, but means hand-written SQL and mapping, with no reactive queries.
Riverpod (with hooks) keeps the dependency graph in one file and swappable in
tests without a mocking library. freezed gives an immutable `Visit` whose
JSON is the server contract; device-only fields stay out of it.

**Design.** The day is drawn as a route: each visit is a stop on a line,
coloured by outcome. Sync uses ticks everyone already reads from messaging
apps: ✓ saved on this phone, ✓✓ sent, always with a word beside them. The
**Log a visit** button sits in the thumb zone, the form has large outcome
tiles and one-tap suggestions of recent shops, and all text meets WCAG AA
contrast, for use in sunlight.

## Did I check my own work?

- `make check` (format, analyze with strict typing, tests) passes, with 14
  tests: a restart against a real database file; the today filter and its
  midnight rollover; the offline queue and reconnect; idempotent resends;
  bounded and manual retries; a signal drop mid-request; a client that
  throws; overlapping syncs; photos; and two full-app widget tests at phone
  size.
- I ran every scenario above on an iPhone simulator; the demo is that run.
  The Android debug APK builds, and `make` was tested from a cold start with
  no simulator running.
- Then I asked a second agent to audit the repo against the brief. Fixed as
  a result:
  - "Today" never rolled over if the app stayed open past midnight.
  - A failed photo copy could leave Save disabled.
  - A client exception could leave a visit stuck on *Sending*.
  - Some text missed WCAG contrast.
- Earlier checks caught a Save that read stale form state, a toolbar that
  overflowed on a real phone width, and an outcome bar that rendered at zero
  height.

**Tooling.** The brief asked for Codex. My Codex plan purchase didn't go
through on OpenAI's side, so I built this with Claude Code, which I already
had. The workflow was what the brief describes: the agent proposed a plan, I
pushed back on it, then we built in small commits with my review between
them.

**Time.** The core and all three stretches took about 80 minutes. The design
pass, the audit fixes and the recording came after.

## What I'd do differently

**Schedule retries per visit, and persist them.** Today one in-memory timer
drives retries for the whole queue. It's simple and bounded, but a save
during an outage pulls everyone's retry forward, and the backoff is lost on
restart. A `nextAttemptAt` column (with jitter) would make retry timing as
durable as the visits, and lets OS background sync wake exactly when work is
due.

## What I'd do next

1. Put a real HTTP client behind `VisitApi`, with timeouts, and treat 4xx
   responses as permanent failures.
2. Feed the online state from `connectivity_plus` plus a reachability check,
   in place of the TEST switch.
3. OS background sync (WorkManager / BGTaskScheduler).
4. Migration tests with `drift_dev schema` (v1 → v2 is checked on a
   simulator, not in CI).
5. GPS per visit, and a daily target in the header ("6 of 12 shops").
