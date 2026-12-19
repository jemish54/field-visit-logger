<div align="center">

<a href="docs/film.mp4"><img src="docs/film-preview.gif" width="720" alt="Field Visits: a 45-second film of the app. Click to watch with sound."></a>

# Field Visits

**A visit is safe the moment you tap Save, with or without signal.**

[▶ 45-second film](docs/film.mp4) · [▶ 90-second unedited demo](docs/demo.mp4) · `make` to run

</div>

---

A field agent logs every shop visit on their phone, and half the time there
is no signal. This app saves each visit to the phone first and syncs it
whenever it can: it retries, survives restarts, and tells the agent exactly
where each visit stands. Nothing is lost when the network drops.

The brief asks four questions. This README answers them in order.

## 1. Does it run?

```sh
make          # boots an iOS simulator or Android emulator if none is running, then runs the app
make test     # 15 tests in about 2 s, no device needed
```

- You need **Flutter 3.50+**. `make` uses [fvm](https://fvm.app) if you have
  it (the version is pinned in `.fvmrc`) and tells you if your Flutter is too
  old.
- Generated code is committed, so there is no build step. Without `make`,
  `flutter run` works too.
- I tested `make` from a cold start, with no simulator running.

**Try it in two minutes.** The **TEST** strip at the top of the screen
simulates the network and the server.

| Do this | You'll see |
|---|---|
| Switch **Signal** off, then log two visits, one with a shop-front photo | Each appears at once as **✓ On phone**; the header says *2 waiting for signal* |
| Kill the app and reopen it | Both visits are still there |
| Switch **Signal** on | **Sending**, then **✓✓ Sent** |
| Turn on **Server errors** and log a visit | **Retrying** for 3 attempts, then **Not sent · Tap to retry**. Turn errors off and tap it. |

## 2. Can you follow it?

Everything hangs on one rule: **the screen shows the database, never the
network.**

```
Log a visit ──insert──▶ SQLite (pending) ──watch──▶ Today's visits
                           ▲       │
                    status │       │ queued
                           │       ▼
                         SyncEngine ──upload──▶ VisitApi (fake, idempotent)

    sync runs on: app start · each save · reconnect · backoff timer · tap to retry
```

Saving is a local insert, so the network can never block or lose it. The
sync engine is the only thing that changes a visit's sync status, and the
list re-renders from a drift `watch()` stream. There is no second copy of the
state to fall out of step.

| The brief | Where it lives |
|---|---|
| Today's visits, and a form (shop, outcome, note) | `today_visits_screen.dart`, `log_visit_screen.dart` |
| Saved on the phone, still there after a restart | `visit_repository.dart` (SQLite via drift) |
| Each visit shows whether it synced; retry on failure | `sync_ticks.dart`, `sync_engine.dart`, `fake_visit_api.dart` |
| ✦ Stretch: shop-front photo | `photo_store.dart`, `photo_field.dart` |
| ✦ Stretch: a test for sync and retry | `test/sync_engine_test.dart` |
| ✦ Stretch: screen recording | [`docs/demo.mp4`](docs/demo.mp4), and a [film](docs/film.mp4) |

```
lib/
├── core/              database, Result<T>, injectable clock, theme
└── features/visits/
    ├── domain/        Visit (freezed), Outcome, SyncStatus, VisitApi
    ├── data/          drift table, repository, sync engine, fake API, photo store
    └── presentation/  providers, the two screens, widgets
```

### Five decisions that keep a visit safe

1. **Save first, sync later.** A visit is written as `pending` before
   anything touches the network.
2. **The phone makes the ID.** Each visit gets a UUID at creation, and the
   server stores by that ID, so resending after a crash can never create a
   duplicate.
3. **No signal is not a failure.** Losing signal, even mid-upload, burns no
   attempt; the visit waits for reconnect. Only real server errors count:
   3 attempts, backing off 2 s then 4 s (capped at 30 s), then *Not sent*
   until the agent taps it.
4. **Crashes are recoverable.** If the app dies mid-upload, the next launch
   puts that visit back in the queue before syncing again.
5. **Photos are copied before the visit is saved.** The picker's file is
   temporary, so the photo goes into app storage first. The database stores
   a *relative* path, because iOS changes the absolute one when the app
   updates. Adding the photo column brought a v2 schema with a tested
   migration.

**Why this stack.**
- **drift (SQLite):** typed schema, queries checked at compile time,
  reactive `watch()` streams and in-memory test databases. sqflite would
  mean hand-written SQL and mapping, with no reactive queries.
- **Riverpod with hooks:** the whole dependency graph lives in one file
  (`providers.dart`) and can be swapped in tests without a mocking library.
- **freezed:** an immutable `Visit` whose JSON is the server contract;
  device-only fields stay out of it.

**Designed for the street, not the demo.**
- **The day is a route:** each visit is a stop on a line, coloured by
  outcome.
- **Sync status uses ticks everyone already reads from messaging apps:** ✓
  saved on this phone, ✓✓ sent, always with a word beside them.
- **The main action sits in the thumb zone:** a big **Log a visit** button.
- **The form is fast:** large outcome tiles, one-tap suggestions of recent
  shops, and Save pinned above the keyboard.
- **Readable in sunlight:** all text meets WCAG AA contrast, with a dark mode
  to match.

## 3. Did I check my own work?

Yes, in three layers.

**Tests.** `make check` runs format, analysis with strict typing, and 15
tests on a real SQLite engine. There are no mocks: the server fake is
plain Dart. The tests cover:
- a restart against a real database file;
- the v1 → v2 migration;
- the today filter and its rollover at midnight;
- the offline queue and reconnect;
- idempotent resends;
- bounded and manual retries;
- signal lost mid-request;
- a client that throws;
- overlapping syncs;
- photos;
- two full-app widget tests at phone size.

**By hand.** I ran every scenario on an iPhone simulator; the
[demo](docs/demo.mp4) is that run, unedited. Dark mode and the photo flow
were checked too, and the Android debug build compiles.

**An independent audit.** I had a second AI agent review the repo against
the brief, as a stranger would. It found real bugs, and I fixed them:

| Found | Fixed |
|---|---|
| "Today" never rolled over if the app stayed open past midnight | It rolls over at midnight and when the app resumes, with a test |
| A failed photo copy could leave Save disabled forever | Save reports the error and stays usable |
| A client exception could leave a visit stuck on *Sending* | It counts as a failed attempt and is retried |
| Some status text missed WCAG contrast | The palette was re-tuned; every pairing passes AA |

Earlier checks had already caught three more: a Save that read stale form
state, a toolbar that overflowed at a real phone width, and an outcome bar
that rendered at zero height.

## 4. What would I do differently?

**Schedule retries per visit, and save the schedule.** Today one in-memory
timer drives retries for the whole queue. It's simple and bounded, but a new
save during an outage pulls every retry forward, and the backoff is lost on
restart. A `nextAttemptAt` column (with jitter) would make retry timing as
durable as the visits themselves. It would also let OS background sync wake
the app exactly when something is due.

**What I'd do next:**
1. A real HTTP client behind `VisitApi`, with timeouts, treating 4xx
   responses as permanent failures.
2. Real connectivity from `connectivity_plus` plus a reachability check,
   replacing the TEST switch. Nothing else would change.
3. OS background sync (WorkManager on Android, BGTaskScheduler on iOS).
4. GPS on each visit, and a daily target in the header ("6 of 12 shops").

## How I built it

The brief asked for Codex. My Codex plan purchase didn't go through on
OpenAI's side, so I used Claude Code, which I already had. I worked the way
the brief describes: the agent proposed a plan, I pushed back, and we built
in small commits that I reviewed one at a time. Where I steered:

- **Design.** The first UI was a generic list. I sent it back to be designed
  around the agent's actual day, which became the route view and the ticks.
- **The real brief.** I had it re-check the work against the exact brief,
  which is how all three stretches were added.
- **Verification.** I didn't take "done" on trust. Every flow was run on a
  simulator, and a second agent audited the result before submission.

**Time.** The core and all three stretches took about 80 minutes. The
design pass, the audit fixes and the film came after.
