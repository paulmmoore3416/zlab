# Lab 08 — Operations: the MVS console and JES2

> **Shift handover:** *"You have the console. Know what's running, what's
> waiting and what's broken, and be able to start, stop, hold, release and
> cancel work without breaking anything else."*

## You will learn

- Where the console is, and MVS (`D`, `S`, `P`, `C`, `V`, `M`, `R`) vs JES2 (`$`) commands
- Displaying the system: active work, initiators, queues, devices, outstanding replies
- Controlling work: hold/release/cancel jobs, drain/start initiators, change classes
- Started tasks: start and stop a service cleanly
- WTORs: messages that wait for an operator reply

## Getting to the console

```bash
zlab console          # the Hercules panel; MVS commands start with /
                      # detach with Ctrl-b d (MVS keeps running)
zlab oper 'D A,L'     # or one command at a time, output printed back
```

On the panel, type `/D A,L` and press Enter. Anything without a `/` goes to
Hercules (the "hardware"): `devlist`, `ipl`, `stop`... Be careful there.

## Look: the morning round

| Command | Shows |
|---|---|
| `D A,L` | active jobs, started tasks and TSO users (the first thing to run) |
| `$DA` | what JES2 thinks is executing |
| `$DI` | initiators: `INIT 1 INACTIVE ******** C=A`, their classes and state |
| `$DQ` | how many jobs wait in each queue/class |
| `$DJnn` | one job by JES number |
| `D R,L` | outstanding WTORs (replies the system is waiting for) |
| `D U,DASD,ONLINE` | disks and their state (lab 10) |
| `D T` | time and date |

Run each one now. `D A,L` on a healthy zlab looks like:

```
IEE102I 16.53.56 26.340 ACTIVITY
   00012 JOBS    00006 INITIATORS
  JES2     JES2     IEFPROC   V=V
  NET      NET      IEFPROC   V=V
  TSO      TSO      STEP1     V=V  S
  FTPD     FTPD     FTPD      V=V  S
  HTTPD    HTTPD    HTTPD     V=V  S
   ...
```

Learn what *should* be there (`JES2`, `NET` = VTAM, `TSO`, `HTTPD` =
z/OSMF/mvsMF, `FTPD`, ...). Spotting what's *missing* is half the job.

## Look: the same picture in SDSF

TK5 includes an SDSF for MVS 3.8. Log on (`zlab tso`, HERC01/CUL8TR) and
choose **S** on the ISPF menu:

```
 SDSF PRIMARY OPTION MENU
     LOG  - Display the system log        DA   - Display active users
     I    - JES2 input queue              O    - JES2 output queue
     H    - held output queue             ST   - status of jobs in the JES2 queues
     PR   - JES2 printers                 INIT - JES2 initiators
```

`ST` lists every job, started task and TSO user with its queue and job
number (`HERC01X JOB 11 PRINT A ...`). On z/OS, SDSF is where operators
spend their day; the console commands above are what SDSF runs for you.

## Do: control work

Use a second terminal with `zlab console` open so you can watch the messages.

### Jobs: hold, release, cancel

```bash
# a job that would run forever, holding a data set (from the scenarios)
zlab job scenarios/loop.jcl &           # returns when it ends; leave it
zlab oper '$DA'                         # HERC01L EXECUTING
zlab oper 'C HERC01L'                   # IEE301I CANCEL COMMAND ACCEPTED -> ABEND S222
```

`S222` = cancelled by the operator. `S122` = cancelled with a dump
(`C jobname,DUMP`). Knowing which one you used matters for the incident note.

Hold and release:

```bash
zlab oper '$PI'                          # drain all initiators: nothing new starts
zlab job scenarios/hello.jcl --quiet &   # it will wait in the input queue
zlab oper '$DQ'                          # see it queued
zlab oper '$SI'                          # start initiators again -> it runs
```

### Initiators and classes

```bash
zlab oper '$DI'          # INIT 1 ... C=A, INIT 2 ... C=BA, ...
zlab oper '$TI1,Z'       # initiator 1 now selects only class Z
zlab oper '$DI1'
zlab oper '$TI1,A'       # put it back
```

> On z/OS JES2 the syntax is `$T I1,CLASS=A`. This JES2 level takes the
> class list positionally. Same concept, different spelling. The incident
> scenario 6 is built around this.

### Started tasks

```bash
zlab oper 'P FTPD'          # stop the FTP server
zlab oper -w 8 'S FTPD'     # start it; look for FTPD054I LISTENING ON ANY PORT 2121
```

`S` = START a procedure from the PROCLIB as a started task, `P` = STOP it,
`F` = MODIFY it (`F BSPPILOT,SHUTNOW` is used in lab 11).

### WTORs: when the system asks

Some programs ask the operator before doing something dangerous. ICKDSF asks
before it rewrites a volume label:

```
*00 ICK003D REPLY U TO ALTER VOLUME 180 CONTENTS, ELSE T
```

`D R,L` lists outstanding replies; you answer with `R 00,U` (or `R 00,T` to
terminate). **Never answer a WTOR you don't understand.** Find out who
owns it first. An unanswered WTOR can hold an entire batch stream.

## Checkpoint

- [ ] From `D A,L` alone you can list which system services are up
- [ ] You can drain and restart initiators and explain the effect on queued work
- [ ] You cancelled a job and know the abend code it ends with
- [ ] You stopped and started a started task

## Practise for real

The incident simulator turns this into on-call work:

```bash
zlab scenario list
zlab scenario start 1      # "batch jobs stuck awaiting execution"
```

Scenarios 1, 2, 3, 4 and 6 are pure console/JES2 problems.

## On real z/OS

Same MVS commands. JES2 adds many more (`$D JOBQ`, `$D SPOOL`,
`$T JOBCLASS`); **SDSF** (`DA`, `ST`, `I`, `O`, `LOG` panels) is the everyday
interface, and automation products (System Automation, OPS/MVS) handle routine
replies and restarts. The console is reached through SDSF `/` commands, HMC,
or an MCS/SMCS console.

## Interview questions

- *What's the first thing you check when "nothing is running"?*
- *Difference between `C` and `P`?* (cancel a job/task vs. stop a started task cleanly)
- *What's a WTOR and how do you find outstanding ones?*
