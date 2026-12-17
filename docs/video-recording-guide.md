# Video Recording Guide

Episode: **"I Broke a Jenkins Pipeline. Find the Mistake."**

A screen-by-screen plan. Target length ~8–12 minutes. Record at 1080p+, hide
any personal info, and keep the browser zoomed enough to read the console.

---

## Pre-flight checklist (before you hit record)

- [ ] Docker Desktop running.
- [ ] `./scripts/start.sh` completed; `http://localhost:8080` reachable.
- [ ] Setup Wizard finished; your admin user created.
- [ ] Three Pipeline jobs created: `demo-working`, `demo-broken`, `demo-fixed`
      (see `README.md` §3).
- [ ] Run `demo-working` **once** beforehand so plugins/workspace are warm and
      the first on-camera run is fast and clean. (Optional but recommended.)
- [ ] Terminal open at the repo root, font size bumped up.
- [ ] Close noisy apps/notifications.

---

## Scene 1 — Show the Jenkins dashboard

**On screen:** Jenkins home at `http://localhost:8080`, showing the three jobs.

**Say:** "This is a local Jenkins running in Docker — nothing in production.
We've got three pipelines: a working one, a broken one, and the fix."

**B-roll:** hover over the job list; open `demo-working` to show its stages
view is empty/clean.

---

## Scene 2 — Introduce the sample app and the pipeline

**On screen:** split between the editor (`app/index.html`, `app/test.sh`) and
`Jenkinsfile`.

**Say:** "The app is just one HTML page plus a shell test. The pipeline has
seven stages: Checkout, Validate, Build, Test, Package, Deploy to a local
directory, and a Post-build verification."

**Show:** scroll the `Jenkinsfile` stage list; point at the `echo` messages that
narrate each stage.

---

## Scene 3 — Execute the WORKING pipeline (green build)

**On screen:** `demo-working` → **Build Now**.

**Do:** click Build Now; open the build → **Console Output**.

**Say:** "Watch each stage print its message and go green. At the end it deploys
to our local lab directory and verifies the version."

**Proof shot:** in the terminal, show the deployment landed locally:

```bash
cat evidence/deploy/VERSION
head -n 5 evidence/deploy/index.html
```

**Capture:** screenshot the all-green Stage View → save to
`evidence/01-working-green.png`.

---

## Scene 4 — Break it: run the BROKEN pipeline (red build)

**On screen:** `demo-broken` → **Build Now**.

**Say:** "Same pipeline, but I've slipped in one small mistake. Let's run it and
watch it fail."

**Result:** the build fails at the **Test** stage (red).

**Capture:** screenshot the red Stage View → `evidence/02-broken-red.png`.

---

## Scene 5 — Investigate using the Console Output

**On screen:** the failed build → **Console Output**.

**Do (narrate each step):**
1. Scroll to the bottom: `script returned exit code 127` and
   `Finished: FAILURE`.
2. Scroll up to the last stage header: `{ (Test)` — "so it's the Test stage."
3. Point at `+ ./app/tests.sh` — "that's the exact command Jenkins ran."
4. Point at `./app/tests.sh: No such file or directory`.

**Say:** "Exit code 127 means *command not found*. Jenkins literally shows the
command it ran — `tests.sh` — but our file is `test.sh`. One stray letter."

**Capture:** screenshot the console error → `evidence/03-console-error.png`.

---

## Scene 6 — Identify the root cause (side-by-side)

**On screen:** editor showing `Jenkinsfile.broken` Test stage vs the repo's
`app/` folder (which has `test.sh`, not `tests.sh`).

**Say:** "Root cause confirmed: a typo in the filename inside the Test stage.
It's not the network, not a flaky dependency — just a name that doesn't exist."

---

## Scene 7 — Fix it and prove success

**On screen:** `demo-fixed` (or edit `demo-broken` to point at
`Jenkinsfile.fixed`), then **Build Now**.

**Say:** "The fix is removing the extra `s`. Nothing else changes. Re-run…"

**Result:** all seven stages green, `Finished: SUCCESS`.

**Proof shot:** terminal again:

```bash
cat evidence/deploy/VERSION    # new version number from the successful build
```

**Capture:** screenshot the green build → `evidence/04-fixed-green.png`.

---

## Scene 8 — Wrap up / takeaways

**Say (teach the method, not just the fix):**
- Read the Console Output **bottom-up**: result → failing stage → exact command
  → error message.
- Memorize common exit codes: **127** = command/file not found, **126** =
  permission denied.
- Keep failures deterministic when teaching: one change, one predictable error.

**Optional outro:** `./scripts/reset.sh` to show a clean slate, or
`./scripts/stop.sh` to shut down.

---

## Shot list / artifacts to save in `evidence/`

| File                         | What it shows                        |
|------------------------------|--------------------------------------|
| `01-working-green.png`       | All stages green (working pipeline). |
| `02-broken-red.png`          | Red Test stage (broken pipeline).    |
| `03-console-error.png`       | `exit code 127` + `No such file...`  |
| `04-fixed-green.png`         | Green again after the fix.           |

## Timing guide (rough)

| Scene | Topic                 | ~Time |
|-------|-----------------------|-------|
| 1     | Dashboard             | 0:45  |
| 2     | App + pipeline        | 1:30  |
| 3     | Working run           | 1:30  |
| 4     | Broken run            | 1:00  |
| 5     | Investigate console   | 2:30  |
| 6     | Root cause            | 1:00  |
| 7     | Fix + success         | 1:30  |
| 8     | Wrap-up               | 1:00  |
