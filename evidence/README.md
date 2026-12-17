# Evidence

Store proof for the video here.

## What goes in this folder

- **`deploy/`** — the local "deployment" target. The pipeline's Deploy stage
  writes `index.html` and `VERSION` here (via a bind mount to `/var/lab-deploy`
  in the container). This folder is **git-ignored** — it's runtime output, not
  source.

- **Screenshots** — capture these while recording (see
  `../docs/video-recording-guide.md`):
  - `01-working-green.png` — working pipeline, all stages green.
  - `02-broken-red.png` — broken pipeline, red Test stage.
  - `03-console-error.png` — Console Output showing `exit code 127`.
  - `04-fixed-green.png` — fixed pipeline, green again.

## Verify the local deployment quickly

```bash
cat evidence/deploy/VERSION
head -n 5 evidence/deploy/index.html
```

> Note: `evidence/deploy/` is created on the first successful build. If it's
> empty, you haven't run the working (or fixed) pipeline yet.
