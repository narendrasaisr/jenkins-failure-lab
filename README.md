# Jenkins Failure Investigation Lab

A reproducible, **local-only** Jenkins environment for the YouTube episode:

> **"I Broke a Jenkins Pipeline. Find the Mistake."**

It runs Jenkins LTS in Docker Desktop, ships a tiny sample app, and provides a
working pipeline, an intentionally broken pipeline, and the one-line fix — so
you can demonstrate a real failure, investigate it from the Console Output, and
fix it on camera.

> ⚠️ Learning/demo environment only. It binds to `127.0.0.1`, keeps Jenkins
> security on, and never deploys to any real/cloud system.

---

## 1. Prerequisites

- macOS with **Docker Desktop** running.
- `docker` + `docker compose` (v2) and `curl` on your PATH.

Check:

```bash
docker --version
docker compose version
```

## 2. Quick start

```bash
cd jenkins-failure-lab
chmod +x scripts/*.sh app/test.sh    # first time only

./scripts/start.sh                   # build image + start Jenkins
./scripts/setup.sh                   # prints the secure admin-password steps
```

Then open <http://localhost:8080> and complete the Setup Wizard.

### Retrieve the initial admin password (securely)

The password is generated **inside the container** and is never stored in this
repo. Read it live:

```bash
docker exec jenkins-failure-lab cat /var/jenkins_home/secrets/initialAdminPassword
```

Paste it into the wizard → *Install suggested plugins* → create your own admin
user (do **not** reuse a production password).

## 3. Create the three pipeline jobs

This repo is the "SCM" for the pipelines. Initialize it as a local Git repo so
Jenkins can `checkout scm`:

```bash
git init -b main
git add -A
git commit -m "Jenkins failure lab"
```

In Jenkins, create **Pipeline** jobs (New Item → Pipeline). For each, under
*Pipeline → Definition* choose **Pipeline script from SCM**, SCM = Git, and:

| Job name            | Repository URL (local path in container)        | Script Path          |
|---------------------|-------------------------------------------------|----------------------|
| `demo-working`      | `/workspace` *(or your Git URL — see note)*     | `Jenkinsfile`        |
| `demo-broken`       | same                                            | `Jenkinsfile.broken` |
| `demo-fixed`        | same                                            | `Jenkinsfile.fixed`  |

> **Note on the repo URL:** the simplest path for a solo demo is to use a Git
> URL you control (e.g. a GitHub repo of this folder). If you prefer fully
> offline, mount this folder into the container and point the job at it, or use
> a *Pipeline script* (paste the Jenkinsfile directly) instead of SCM. The
> Jenkinsfiles use `checkout scm`, which works with any configured SCM.

## 4. The demo flow

1. **Run `demo-working`** → green build, all 7 stages pass, app "deployed" to
   the local lab dir (`evidence/deploy/`).
2. **Run `demo-broken`** → fails at the **Test** stage.
3. **Investigate** via *Console Output* (see `docs/troubleshooting.md`).
4. **Run `demo-fixed`** → green again. The only change is one character.

## 5. Project structure

```
jenkins-failure-lab/
├── docker-compose.yml      # local-only Jenkins service (127.0.0.1:8080)
├── Dockerfile.jenkins      # Jenkins LTS + lab plugins (pinned version)
├── plugins.txt             # pipeline + git plugins
├── Jenkinsfile             # WORKING pipeline (7 stages)
├── Jenkinsfile.broken      # one deliberate bug (Test stage)
├── Jenkinsfile.fixed       # the one-character fix
├── scripts/                # start / stop / verify / setup / reset
├── app/                    # sample app: index.html + test.sh
├── docs/                   # architecture, troubleshooting, recording guide
└── evidence/               # local deploy target + screenshots for the video
```

## 6. Scripts

| Script               | What it does                                                        |
|----------------------|---------------------------------------------------------------------|
| `scripts/start.sh`   | Build image and start Jenkins; waits until it's reachable.          |
| `scripts/stop.sh`    | Stop lab, **keep** the data volume.                                 |
| `scripts/verify.sh`  | Poll `http://localhost:8080` until Jenkins is up.                   |
| `scripts/setup.sh`   | Print secure admin-password retrieval steps (and show it if up).    |
| `scripts/reset.sh`   | **Destructive**, confirmation-gated wipe of lab data only.          |

## 7. The deliberate bug (spoiler)

In `Jenkinsfile.broken`, the Test stage runs `./app/tests.sh` — a filename that
doesn't exist (the real script is `app/test.sh`). The shell exits non-zero
(`No such file or directory`, exit 127) and Jenkins marks the build **FAILURE**
at the Test stage. The fix removes the stray `s`. Full walkthrough in
`docs/troubleshooting.md`.

## 8. Security notes

- Bound to loopback (`127.0.0.1`) only — not exposed to your network.
- Jenkins security + Setup Wizard stay **enabled**; no baked-in admin password.
- No admin credentials are committed; `.gitignore` blocks common secret files.
- Never point this lab at production systems.

## 9. Teardown / reset

```bash
./scripts/stop.sh     # stop, keep data
./scripts/reset.sh    # wipe lab data (asks you to type RESET)
```
