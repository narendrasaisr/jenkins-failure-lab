# Troubleshooting Guide — The Broken Pipeline

This is the heart of the episode: a **real** Jenkins failure, how it looks in
the Console Output, and how to reason from the log to the root cause.

---

## 1. The deliberate bug

File: `Jenkinsfile.broken`, **Test** stage.

```groovy
stage('Test') {
    steps {
        echo '==> [Test] Running the sample-app validation test...'
        sh '''
            set -e
            chmod +x app/test.sh
            ./app/tests.sh          <-- BUG: should be ./app/test.sh
        '''
    }
}
```

**The incorrect line:** `./app/tests.sh`
**The correct line:** `./app/test.sh`

Exactly one character wrong (a stray `s`).

## 2. Why it fails

- The shell step runs with `set -e` → the script aborts on the first command
  that returns a non-zero exit code.
- There is no file called `app/tests.sh` in the repo (the real file is
  `app/test.sh`).
- Trying to execute a non-existent file makes the shell print
  `No such file or directory` and return **exit code 127**.
- A non-zero exit from a `sh` step makes Jenkins fail that stage → the whole
  build is marked **FAILURE**.

This is deterministic: it fails the same way every time, on every machine, with
no network or dependency involved.

## 3. The expected Jenkins error (Console Output)

You will see something very close to this at the **Test** stage:

```
[Pipeline] stage
[Pipeline] { (Test)
[Pipeline] echo
==> [Test] Running the sample-app validation test...
[Pipeline] sh
+ chmod +x app/test.sh
+ ./app/tests.sh
/var/jenkins_home/workspace/demo-broken@tmp/durable-xxxx/script.sh: line 3: ./app/tests.sh: No such file or directory
[Pipeline] }
[Pipeline] // stage
...
ERROR: script returned exit code 127
Finished: FAILURE
```

Key signals:
- `+ ./app/tests.sh` — the exact command Jenkins ran (lines starting with `+`
  are the shell echoing each command because of the trace).
- `No such file or directory` — the shell couldn't find that file.
- `script returned exit code 127` — 127 is the classic "command not found".
- `Finished: FAILURE` — final build result.

## 4. How to find the root cause from Console Output

Step-by-step, exactly what to do on camera:

1. On the job page, click the **red** build in *Build History*.
2. Click **Console Output**.
3. Read from the bottom up: find `Finished: FAILURE` and `exit code 127`.
4. Scroll up to the **last stage header** that printed — here `{ (Test)`.
   That tells you *which stage* failed.
5. Look at the `+` lines in that stage — they are the real commands executed.
   The suspicious one is `+ ./app/tests.sh`.
6. Read the error on the next line: `./app/tests.sh: No such file or directory`.
7. Compare to the repository: there is `app/test.sh`, not `app/tests.sh`.
   → **Root cause: a typo in the script filename.**

### Reasoning shortcut (teach this)

> Exit code **127** almost always means *"I tried to run something that isn't
> there"* — a misspelled command, a missing binary, or a wrong path. Start by
> re-reading the exact command on the `+` line.

## 5. The fix

In `Jenkinsfile.fixed`, the Test stage uses the correct filename:

```groovy
./app/test.sh      // removed the stray 's'
```

Nothing else changes. Re-run (`demo-fixed`) → all 7 stages pass →
`Finished: SUCCESS`.

## 6. Other common beginner failures (bonus talking points)

These are NOT used by the lab's single deliberate bug, but are great to mention:

| Symptom in Console Output                         | Likely cause                                  |
|---------------------------------------------------|-----------------------------------------------|
| `exit code 127` / `command not found`             | Typo or missing tool on PATH (our bug).       |
| `exit code 126` / `Permission denied`             | Script not executable (`chmod +x`).           |
| `No such property` / Groovy stack trace           | Jenkinsfile syntax / undefined variable.      |
| Hangs then `timeout exceeded`                     | A step waiting forever (use `timeout {}`).    |
| `checkout scm` fails with auth error              | Wrong Git URL/credentials in the job config.  |

## 7. Lab self-check (no Jenkins needed)

You can prove the behavior locally before recording:

```bash
cd jenkins-failure-lab
set -e
./app/test.sh      # works  -> prints "All checks passed"
./app/tests.sh     # fails  -> "No such file or directory", echo $? -> 127
```
