# Lab 11 — IPL, orderly shutdown and restart

> **Maintenance window, Sunday 02:00:** *"Shut the system down cleanly for
> the PARMLIB change, IPL it, and confirm all services are back before
> 03:00. If anything doesn't come back, you own it."*

Bringing a system down and up again is the operator's most visible job.
Doing it in the wrong order loses work or corrupts the spool.

## You will learn

- The orderly shutdown sequence and *why* each step is in that order
- What an IPL is: load the nucleus from the SYSRES volume, read PARMLIB, start JES2
- Watching an IPL on the console, and what "system up" really means
- Cold vs warm start (JES2), CLPA, and what TK5 automates for you

## Part 1: shut down by hand

First do it manually on the console (`zlab console`; MVS commands need the `/`).
Log off any TSO sessions first.

| # | Command | Wait for | Why |
|---|---|---|---|
| 1 | `/F BSPPILOT,SHUTNOW` | `$HASP099 ALL AVAILABLE FUNCTIONS COMPLETE` | stops started tasks (TSO, VTAM, HTTPD, FTPD...) in dependency order |
| 2 | `/$PJES2` | `$HASP085 JES2 TERMINATION COMPLETE` | JES2 checkpoints the spool and ends; only when no jobs are running |
| 3 | `/Z EOD` | `IEE334I HALT EOD SUCCESSFUL` | end of day: flush logs and SMF buffers to disk |
| 4 | `/QUIESCE` | the CPU goes into a wait state | stop the processor |
| 5 | `stopall`, `sysclear`, `exit` | Hercules closes | "power off" the emulated machine (Hercules commands, no `/`) |

This is the real sequence (taken from TK5's own `scripts/shutdown`), and zlab
ran it end to end while being built:

```
+BSPPILOT - Running script SHUTNOW
$HASP099 ALL AVAILABLE FUNCTIONS COMPLETE
$PJES2
$HASP085 JES2 TERMINATION COMPLETE
Z EOD
IEE334I HALT     EOD SUCCESSFUL
QUIESCE
HHC02311I sysclear completed
```

Things to try and understand while you do it:

- Try `$PJES2` while a job is running. JES2 won't stop; it waits for the job.
  That's what you want. Find and handle the job (lab 08).
- If HTTPD is already stopped (after step 1), `zlab job` no longer works: no
  z/OSMF. Know which of your tools depend on which started task.

## Part 2: IPL and verify

```bash
zlab ipl        # starts Hercules, which IPLs from device 390 (TK5RES)
zlab console    # watch it
```

What you are watching:

1. Hercules loads the IPL text from the SYSRES volume and the nucleus starts.
2. MVS reads `SYS1.PARMLIB(IEASYS00)`: page data sets, `CLPA` (rebuild the
   link pack area), `VAL=00` (VATLST00, lab 10), `CMD=00` (commands to issue
   at IPL).
3. `COMMND00` starts `BSPPILOT`, then `JES2` with `PARM='WARM,NOREQ'`. A **warm**
   start keeps the spool (jobs and output survive). A **cold** start formats
   the spool and everything on it is lost.
4. Started tasks come up: VTAM (`NET`), `TSO`, `UFSD`, `FTPD`, `HTTPD`...
5. `MVS038J MVS 3.8j TK5 system initialization complete`

**Your verification checklist:** don't say "it's up" until each item is true:

```bash
zlab oper 'D A,L'          # JES2, NET, TSO, HTTPD, FTPD present
zlab oper '$DI'            # 6 initiators, INACTIVE (idle), right classes
zlab oper 'D U,DASD,ONLINE' # every volume incl. ZLAB01 from lab 10
zlab oper 'D R,L'          # IEE111I NO OUTSTANDING REQUESTS
zlab job scenarios/hello.jcl # a real job runs: CC 0000
zlab jobs 'HERC01*'        # yesterday's output is still on the spool (warm start)
```

## Part 3: the automated way

Once you can do it by hand, use the automation:

```bash
zlab shutdown    # runs TK5's scripts/shutdown via Hercules automation (HAO)
zlab ipl
zlab down        # shutdown + power off the whole VM
```

Look at how TK5 automates it: Hercules' **HAO** (Hercules Automatic Operator)
waits for message IDs and fires the next command:

```
hao tgt HASP099
hao cmd script scripts/pjes2
hao tgt HASP085
hao cmd script scripts/z_eod
```

That's the same idea as message-driven automation on z/OS (System Automation,
OPS/MVS, NetView): *when you see message X, do Y*.

## Field note: two traps found building zlab

- The `F BSPPILOT,SHUTNOW` command was **ignored** when sent before the IPL
  had finished (`BSPPILOT - Script processor already active`). `mvs-halt` now
  waits for `MVS038J` first. Rule: never start a shutdown while the startup
  automation is still running.
- TK5's `unattended/mode` file ships with a Windows CRLF, so `./mvs` silently
  started Hercules in **daemon mode** with its command input connected to
  nothing: the console looked alive but ignored every command.
  [`tools/mvs-start`](../../tools/mvs-start) fixes the file before starting.

## Checkpoint

- [ ] You did the manual shutdown and can explain the order
- [ ] After IPL your checklist is all green, including ZLAB01 and old spool output
- [ ] You can explain warm vs cold start and what CLPA does

## On real z/OS

IPL from the HMC (load address + load parm selecting `LOADxx`), PARMLIB with
`IEASYSxx` and many more members, `S JES2` usually automated, and a sysplex
shutdown with `V XCF,sysname,OFFLINE`. Change management, IPL checklists and
"what must be up" (CICS, Db2, MQ...) are the same discipline at bigger scale.

## Interview questions

- *Walk me through an orderly shutdown.*
- *JES2 warm vs cold start?*
- *After an IPL, how do you know the system is really ready?*
