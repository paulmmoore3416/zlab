# Lab 01 — First contact: IPL, console, TSO/ISPF

> **Day one on the operations team.** *"Here's the system. Bring it up, tell
> me what's running, log on, and find your way around."*

## You will learn

- What you're actually running: VM → Hercules (the "hardware") → MVS 3.8J (the OS)
- The master console, and the difference between Hercules and MVS commands
- Logging on to TSO over a 3270 terminal, ISPF, and the TSO READY prompt
- Where everything is: system data sets, your data sets, the spool

## 1. Bring it up

```bash
./zlab setup     # once: QEMU + xorriso
./zlab up        # first time ~10-15 min; later ~1 min
./zlab status
```

```
VM:   running   pid 12345, state in ~/.local/share/zlab
MVS:  up        z/OSMF http://localhost:8080   3270 localhost:3270   Hercules http://localhost:8038
```

Three layers, three kinds of command:

| Layer | What it is | You talk to it with |
|---|---|---|
| Ubuntu VM | an ordinary Linux box hosting the emulator | `zlab ssh` |
| Hercules | emulates an IBM 3033 mainframe: CPU, memory, disks, terminals | Hercules commands on the panel (`devlist`, `ipl`) |
| MVS 3.8J | the operating system | MVS/JES2 commands (prefix `/` on the panel), TSO, JCL |

## 2. The console

```bash
zlab console
```

You are looking at the Hercules panel. The scrolling area is the MVS master
console: every message the system writes. At the bottom is the command line
(`herc =====>`). Type, with the slash:

```
/D T
/D A,L
/$DA
```

Leave with **Ctrl-b d** (detach; MVS keeps running). Never type `quit` or
`exit` there unless you mean to switch off the mainframe.

The same commands work one at a time from your shell:

```bash
zlab oper 'D A,L'
```

Look at the `D A,L` output and identify: `JES2` (job entry subsystem),
`NET` (VTAM, the network), `TSO`, `HTTPD` (web server running z/OSMF REST),
`FTPD`. You'll meet each one again.

## 3. Log on to TSO

```bash
zlab tso
```

1. A TK5 logo screen appears. Press **Clear** (key table below); if the
   keyboard is locked, press **Reset** first.
2. `Logon ===>` type **HERC01**, Enter; password **CUL8TR**.
3. After the broadcast messages, press Enter until the **ISPF Primary Option
   Menu** appears.

| 3270 key | x3270 | c3270 (default keymap) |
|---|---|---|
| Enter | Enter | Enter |
| Clear | `Alt-c` | `Ctrl-a` then `c` |
| PF3 (back/end) | F3 | F3 |
| PA1 (attention) | `Alt-1` | `Ctrl-a` then `1` |
| Reset (unlock keyboard) | `Alt-r` | `Ctrl-r` |
| Quit the emulator | menu | `Ctrl-a` then `q` |

You'll see your NOTIFY messages first (`$HASP165 JOB 11 HERC01X ENDED-
ABENDED SYSTEM 0C7`: your jobs report back at logon), a welcome box and a
fortune cookie, then:

```
                            ISPF primary option menu
 Option  ===>
    0  ISPF PARMS    Specify terminal and user parms
    1  BROWSE        Display source data using Review
    2  EDIT          Change source data using Revedit
    R  RPF           Browse, EDIT, Reset, PDS with RPF
    3  UTILITIES     Perform utility functions
    4  FOREGROUND    Invoke language processors
    5  BATCH         Submit job for language processing
    6  COMMAND       Enter TSO command or CLIST
    S  SDSF          Spool Display and Search facility
    T1 TK5           Summary of changes made in TK5
    X  EXIT          Terminate ISPF using log and list defaults
```

Explore:

- **1** Browse `SYS1.PARMLIB(IEASYS00)`: always browse before you edit a system member
- **3** Utilities: data set and library utilities
- **S** SDSF: `ST` (status of all jobs), `DA` (active), `O`/`H` (output),
  `LOG` (system log), `INIT`. This is the panel z/OS operators live in.
- **PF3** back out; from the menu PF3 / `X` reaches the TSO `READY` prompt; `LOGOFF`

At the `READY` prompt try plain TSO commands:

```
LISTCAT LEVEL(HERC01)
LISTDS 'SYS1.PARMLIB' MEMBERS
TIME
```

## 4. The same system, from a modern client

Everything you just did on a 3270 screen is also an API:

```bash
zlab info
zlab ds 'SYS1.P*'
zlab members SYS1.PROCLIB | head
zlab cat 'SYS1.PARMLIB(IEASYS00)' | head -20
```

`IEASYS00` is the system's main configuration member: page data sets, which
`VATLSTxx`, `COMMNDxx`, `SMFPRMxx` to use. You'll change one of those in lab 10.

## Checkpoint

- [ ] You can explain VM vs Hercules vs MVS and which commands go where
- [ ] You logged on as HERC01, used ISPF browse, reached READY and logged off
- [ ] From `D A,L` you can name five system tasks and what they do

## On real z/OS

The console is reached through an MCS/SMCS console, SDSF (`/` commands) or
the HMC; ISPF is the same idea with many more options (3.4 DSLIST, SDSF,
z/OS UNIX), and logon goes through VTAM and RACF exactly as it does here.
