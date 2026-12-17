# Lab Architecture

## Overview

A single Jenkins LTS controller runs in Docker Desktop and executes declarative
pipelines on its built-in node (`agent any`). The pipelines build a static HTML
sample app, test it with a shell script, package it, and "deploy" it to a local
directory that is bind-mounted from the host. Nothing leaves your machine.

```
            macOS host (Docker Desktop)
┌──────────────────────────────────────────────────────────┐
│                                                            │
│   127.0.0.1:8080 ──► Jenkins controller container          │
│                      (jenkins-failure-lab)                 │
│                        image: jenkins-failure-lab:lts      │
│                        base:  jenkins/jenkins:2.516.1-lts  │
│                                                            │
│   Volumes:                                                 │
│     jenkins-failure-lab_home ─► /var/jenkins_home          │
│       (jobs, config, plugins, build history — persistent)  │
│     ./evidence/deploy ───────► /var/lab-deploy             │
│       (local "deployment" target the pipeline writes to)   │
│                                                            │
│   Network: jenkins-lab-net (isolated bridge)               │
└──────────────────────────────────────────────────────────┘
```

## Components

| Component        | Choice                               | Why                                              |
|------------------|--------------------------------------|--------------------------------------------------|
| Container engine | Docker Desktop + Compose v2          | Standard local dev on macOS.                     |
| Jenkins          | `jenkins/jenkins:2.580.3-lts-jdk21`  | Pinned LTS line; stable, long-term supported.    |
| Plugins          | `workflow-aggregator`, `git`, …      | Declarative Pipeline + Git checkout + nicer UI.  |
| Agent            | built-in node (`agent any`)          | Simplest possible for a single-machine demo.     |
| SCM              | Git (local repo or your Git URL)     | Pipelines use `checkout scm`.                    |
| Deploy target    | bind mount `./evidence/deploy`       | Keeps "deploy" local and inspectable on host.    |

## Pipeline stages (working pipeline)

1. **Checkout** — `checkout scm` pulls the repo into the workspace.
2. **Validate** — asserts `app/index.html` and `app/test.sh` exist.
3. **Build** — injects the version into `build/index.html` (simulated build).
4. **Test** — runs `app/test.sh` (deterministic shell validation).
5. **Package** — `tar.gz` the build output; archive as a Jenkins artifact.
6. **Deploy to local lab directory** — copy artifact contents to `/var/lab-deploy`.
7. **Post-build verification** — re-read the deployed `VERSION` and assert it
   matches the built version.

## Persistence & isolation

- **Persistent:** `jenkins-failure-lab_home` survives `stop`/`start`.
- **Ephemeral:** the per-build `build/` dir is cleaned in the `post { always }`.
- **Network:** a dedicated bridge network, not shared with other projects.
- **Exposure:** ports published to `127.0.0.1` only.

## Why pin versions?

Using `:latest` makes the lab non-reproducible — a viewer who follows the video
six months later could get a different Jenkins/plugin set and a different error
message. Pinning `2.516.1-lts-jdk21` guarantees the exact console output the
tutorial relies on.
