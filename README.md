# zlab: a mainframe you can break

**A hands-on z/OS operations and systems-administration lab that runs on a laptop.**
One command builds a VM running a real IBM MVS operating system (MVS 3.8J, the
ancestor of z/OS) on the Hercules mainframe emulator. Around it you get
z/OS-style tooling (**z/OSMF REST, the Zowe CLI, JES2, TSO/ISPF over 3270, RACF-style
security**), 14 guided labs, and an **incident simulator** that breaks the system
the way production breaks and checks how you fix it.

[![verify](https://github.com/paulmmoore3416/zlab/actions/workflows/verify.yml/badge.svg)](https://github.com/paulmmoore3416/zlab/actions/workflows/verify.yml)
[![live MVS](https://github.com/paulmmoore3416/zlab/actions/workflows/live.yml/badge.svg)](https://github.com/paulmmoore3416/zlab/actions/workflows/live.yml)
![labs](https://img.shields.io/badge/lab%20jobs%20verified-28%2F28-brightgreen)
![scenarios](https://img.shields.io/badge/incident%20scenarios%20verified-7%2F7-brightgreen)
![license](https://img.shields.io/badge/license-MIT-blue)

```text
$ zlab up
==> Booting the VM (4 vCPU, 6G RAM)
==> waiting for MVS to IPL (about a minute) ....... up

$ zlab job labs/05-cobol-batch-application/03-run.jcl --dd RPTOUT
Submitted HERC01R JOB00025
HERC01R JOB00025 ended: CC 0004
  IEF142I HERC01R RUN - STEP WAS EXECUTED - COND CODE 0004
  IEF142I HERC01R NOTIFY - STEP WAS EXECUTED - COND CODE 0000
 100003   CENTRAL HOSPITAL      TX    125,000.00  20261130  *OVER LMT*

$ zlab scenario start 2
  INC0104377  P2  Batch / Billing
  Job HERC01BL (customer billing report) started 40 minutes ago and is still
  'executing' but has not used any CPU and written nothing. ...
```

## Why this exists

The mainframe still runs most of the world's card payments, airline bookings and
government benefits, and the people who keep it running are retiring faster than
they're replaced. The usual way in is a job that already gives you mainframe
access. zlab is the other way in: a system you own completely, where you can IPL,
drain initiators, cancel jobs, add a disk, lock down data and break things on
purpose, then practise the same skills on IBM's free
[Z Xplore](https://www.ibm.com/z/resources/zxplore) z/OS system.

## Quick start

Linux x86-64 with KVM (developed and tested on Arch Linux); other distros, macOS and WSL2 in
[docs/install.md](docs/install.md). About 8 GB RAM free, 15 GB of disk, and
internet for the first build (~1 GB of downloads, 10-15 minutes).

```bash
git clone https://github.com/paulmmoore3416/zlab.git && cd zlab
./zlab setup        # installs QEMU + xorriso (asks for sudo)
./zlab up           # builds the VM, installs MVS 3.8J TK5, IPLs it
./zlab tso          # 3270 terminal: logon HERC01, password CUL8TR
```

Then start at **[Lab 01](labs/01-first-contact/)**. Put `zlab` on your PATH
with `ln -s "$PWD/zlab" ~/.local/bin/zlab`.

## What you'll be able to do

| # | Lab | You will… |
|---|---|---|
| 01 | [First contact](labs/01-first-contact/) | IPL, use the console, log on to TSO/ISPF, find your way around |
| 02 | [JCL and JES2](labs/02-jcl-and-jes2/) | write and submit jobs, read job logs and return codes |
| 03 | [Data sets and catalogs](labs/03-datasets-and-catalogs/) | PDS libraries, IEBCOPY, master catalog → alias → user catalog, VTOC |
| 04 | [VSAM with IDCAMS](labs/04-vsam-idcams/) | define/load/print a KSDS, back up and restore with EXPORT/IMPORT |
| 05 | [COBOL batch application](labs/05-cobol-batch-application/) | source → compile → link → load library → production run driven by RC |
| 06 | [Abend troubleshooting](labs/06-abend-troubleshooting/) | diagnose S0C7, S806, JCL ERROR, S013-18, SD37 from job output and a dump |
| 07 | [Sort, GDGs, batch flow](labs/07-sort-gdg-batch-flow/) | SORT, generation data groups, PROCs with symbolics, reruns |
| 08 | [Console and JES2 operations](labs/08-operations-console-jes2/) | `D A,L`, `$DI`, cancel/hold/release, initiators, started tasks, WTORs |
| 09 | [Security (RAKF ≈ RACF)](labs/09-security-rakf/) | users, groups, data set profiles, PERMIT, S913, refresh, back-out |
| 10 | [Storage / DASD](labs/10-storage-dasd-management/) | install a new disk volume end to end and make it survive an IPL |
| 11 | [IPL and shutdown](labs/11-ipl-shutdown-recovery/) | the orderly shutdown sequence by hand, IPL, post-IPL verification |
| 12 | [REXX, z/OSMF REST, Zowe](labs/12-rexx-and-zowe-automation/) | REXX in batch, REST with curl, the Zowe CLI against your own system |
| 13 | [**Incident response capstone**](labs/13-incident-response-capstone/) | 7 on-call scenarios, auto-graded |
| 14 | [Bridge to modern z/OS](labs/14-bridge-to-modern-zos/) | what transfers, what's different, and repeating it on IBM Z Xplore |

Each lab is framed as a ticket or change request. Each one ends with a
checkpoint, a *break it, fix it* exercise, an **"On real z/OS"** section and
interview questions.

## The incident simulator

```bash
zlab labs-setup               # once
zlab scenario list
zlab scenario start 5         # Nightly report abended S0C7, due by 08:00
zlab scenario hint 5 2
zlab scenario check 5
  PASS  Feed has no non-numeric balances
  PASS  Customer 300003 balance corrected to 0012500.20
  PASS  HERC01NB rerun completed RC <= 4
```

The checks grade *how* you fixed it, not only that the symptom went away. Resubmit the
payroll job instead of releasing it and you fail. Open a data set to everyone
instead of permitting one user and you fail. That's how real on-call work gets judged.

## How it works

```mermaid
flowchart LR
  subgraph Host["Your machine"]
    CLI["zlab CLI<br/>zosmf.py / curl / Zowe"]
    T3270["x3270 / c3270"]
  end
  subgraph VM["Ubuntu 24.04 VM (QEMU/KVM)"]
    subgraph Herc["Hercules 4.9 (S/370 emulator)"]
      MVS["MVS 3.8J TK5<br/>JES2 · TSO/ISPF · VTAM<br/>RAKF · BREXX · COBOL"]
      HTTPD["HTTPD + mvsMF<br/>(z/OSMF REST API)"]
    end
    tools["mvscmd · zscenario · zlab-newvol<br/>Zowe CLI · GnuCOBOL · Regina REXX"]
  end
  CLI -- "localhost:8080 REST" --> HTTPD
  T3270 -- "localhost:3270 TN3270" --> MVS
  CLI -- "ssh :2222" --> tools
  tools -- "Hercules panel (tmux)" --> MVS
```

- **[TK5](https://www.prince-webdesign.nl/tk5)** (MVS 3.8J Turnkey 5 Update 6 by
  Rob Prins and contributors) supplies the operating system, JES2, TSO/ISPF,
  COBOL, RAKF, BREXX and **mvsMF**, an implementation of the z/OSMF REST API.
- `zlab` provisions an Ubuntu cloud image with cloud-init plus an idempotent
  [`provision.sh`](scripts/provision.sh), runs MVS as a systemd service (IPL at
  boot, **orderly shutdown** at poweroff), and forwards only to `127.0.0.1`.
- [`tools/zosmf.py`](tools/zosmf.py) is a ~200-line, standard-library z/OSMF
  client: submit, wait, return code, spool, data sets, console.

Read [docs/architecture.md](docs/architecture.md) for the details.

## Verified, not just written

Every lab job is run against a live system by [`tests/run.sh`](tests/run.sh),
including the ones that are *supposed* to fail:

```text
  PASS  05-cobol-batch-application/03-run.jcl                            CC 0004
  PASS  06-abend-troubleshooting/01-s0c7-bad-data.jcl                    ABEND S0C7
  PASS  06-abend-troubleshooting/03-jcl-error-dsn.jcl                    JCL ERROR
  PASS  09-security-rakf/05-read-as-user.jcl (as AUDITR1)                CC 0000
  PASS  09-security-rakf/05-read-as-user.jcl (as HERC03)                 ABEND S913
28/28 lab jobs behaved as expected
```

[`tests/scenarios.sh`](tests/scenarios.sh) breaks each incident scenario,
checks that the checker fails, applies the reference fix and checks that it
passes (7/7). CI lints all JCL (column 72!), compiles and runs the COBOL with
GnuCOBOL and shellchecks the scripts on every push, and the **live-MVS**
workflow IPLs MVS 3.8J on a GitHub runner every week and runs every lab job
and incident scenario against it.

The labs keep a **field notes** section with the real problems hit while
building them, such as a CRLF in TK5's config that silently disabled the console,
a VSAM `IMPORT` that fails unless the export has a `BLKSIZE`, and a REXX exec
truncated to zero lines by `/*` in column 1. They're collected in
[docs/field-notes.md](docs/field-notes.md).

## Honest scope

MVS 3.8J is from the early 1980s: 24-bit, no USS, no SMS, no Db2/CICS. It is
**not** z/OS, and nothing here pretends it is. What carries over is large (JCL,
JES2, the console, catalogs, VSAM, abend analysis, security concepts, z/OSMF/Zowe,
operational discipline), and [Lab 14](labs/14-bridge-to-modern-zos/) maps
every lab onto real z/OS via IBM Z Xplore. Running modern z/OS yourself requires an
IBM license (ZD&T / zPDT).

## Everyday commands

```text
zlab up | down | status          VM + MVS lifecycle
zlab tso                         TSO/ISPF (HERC01/CUL8TR, HERC03/PASS4U)
zlab console                     MVS master console (Hercules panel)
zlab oper 'D A,L'                one operator command
zlab job FILE.jcl [--dd DD]      submit, wait, show RC/output
zlab jobs 'HERC01*'              the spool
zlab scenario start N            incident simulator
zlab test                        verify all labs against your system
```

Full reference: [docs/cheatsheet.md](docs/cheatsheet.md).

## Credits and licensing

zlab's own code and docs are MIT licensed ([LICENSE](LICENSE)). It downloads
and runs, but does not redistribute:
**MVS 3.8J** (IBM, public domain) packaged as **TK5** by Rob Prins and the
TK4-/TK5 contributors; **Hercules** SDL Hyperion (Q Public License);
**RAKF**, **BREXX/370**, **mvsMF**, **UFSD**, **FTPD** and the other community
packages included in TK5 under their own licenses. IBM, z/OS, RACF, CICS and Db2
are trademarks of IBM. This project is not affiliated with or endorsed by IBM.

Built by **Paul Moore** as a working lab for z/OS operations and systems administration.
Issues and pull requests (new scenarios especially) are welcome.
