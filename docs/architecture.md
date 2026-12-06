# Architecture

```
host (Linux/macOS)                    Ubuntu 24.04 guest (QEMU/KVM)
──────────────────                    ──────────────────────────────────────────
zlab (bash) ──ssh :2222──────────────▶ sshd ─ mvscmd, zscenario, zlab-newvol, zowe
tools/zosmf.py ─HTTP :8080───────────▶ ┐
zowe / curl    ─HTTP :8080───────────▶ │  Hercules 4.9 (tmux session "mvs")
x3270 / c3270  ─TN3270 :3270─────────▶ │   └─ S/370 3033, 16 MB, MVS 3.8J TK5
browser        ─HTTP :8038 (Hercules)▶ │       ├─ JES2, VTAM, TSO/ISPF, RAKF
ftp            ─:2121────────────────▶ │       ├─ HTTPD + mvsMF  (z/OSMF REST)
nc             ─:3505 card reader────▶ ┘       └─ FTPD, UFSD, BREXX, COBOL, SORT
```

All forwards bind to `127.0.0.1`; nothing is exposed to your network.

## Components

| Piece | Role |
|---|---|
| `zlab` | host CLI: builds/boots the VM (cloud image + cloud-init), syncs the repo in, provisions, IPLs, and wraps everyday tasks |
| `cloud-init/user-data.tpl` | minimal guest config: the `zlab` user, the SSH key, base packages |
| `scripts/provision.sh` | idempotent guest setup: packages, TK5 download + SHA-256, tools, systemd unit, Zowe CLI + profile |
| `mvs.service` | `ExecStart` runs `mvs-start` in tmux (Hercules panel = master console); `ExecStop` runs `mvs-halt` (orderly shutdown) |
| `tools/mvs-start` | fixes TK5's CRLF mode file, rotates logs, `exec ./mvs` |
| `tools/mvs-halt` | waits for IPL completion, runs TK5's `scripts/shutdown` via Hercules, waits for exit |
| `tools/mvscmd` | sends a command to the panel with `tmux send-keys` and prints the new lines of `log/3033.log` |
| `tools/zosmf.py` | stdlib z/OSMF client: `restjobs`, `restfiles`, `restconsoles`; JCL column lint |
| `tools/zscenario` | incident simulator: scenario classes with `start/check/hint/reset` |
| `tools/zlab-newvol` | builds a 3390 image with `dasdload`, attaches it, records it in `conf/local.cnf` |
| `tests/run.sh` + `expected.txt` | runs every lab job, compares RC/abend with the expected result |
| `tests/scenarios.sh` | break → check fails → reference fix → check passes, for every scenario |

## Why these choices

- **A VM, not a container.** The lab includes IPLs, a systemd service, attaching
  disks and killing things. A VM gives a disposable, realistic host with no
  privileges needed on yours, and `zlab destroy` resets everything.
- **TK5's own scripts, not a re-implementation.** IPL and shutdown use TK5's
  `ipl.rc` and HAO automation, so the lab teaches the system as its maintainers
  built it. zlab only fixes what's broken (the CRLF) and wraps it.
- **z/OSMF REST as the main interface.** It's what z/OS shops automate against,
  what Zowe uses, and what IBM Z Xplore exposes, so the skills carry over.
- **Verification as a feature.** Every lab job and scenario is exercised
  against a live system; docs that drift from reality get caught.
