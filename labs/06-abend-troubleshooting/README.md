# Lab 06 — Abend troubleshooting: the on-call core skill

> **Your pager goes off at 02:14.** Five production jobs have failed in five
> different ways. For each one: classify it, find the root cause from the job
> output alone, fix it, rerun it, and write one line for the handover log.

Every mainframe operations or support job interview comes down to *"Job X
abended with code Y. What do you do?"*. This lab gives you five real ones,
all reproduced on the live system.

Run `zlab labs-setup` first if you skipped labs 02 and 05 (the jobs need the
customer file and the CUSTRPT load module).

## The method (use it every time)

1. **What failed and how?** `zlab jobs`, or the first lines of the job log:
   `ABEND Sxxx`, `ABEND Unnnn`, `JCL ERROR`, or `CC nnnn`.
2. **Where?** Which step: `IEF450I jobname stepname - ABEND Sxxx`, `IEF472I`.
3. **Why?** The *message just before* the abend usually names the culprit
   (`IEC...I`, `IEF...I`, `CSV...I`). Look it up: the **reason code** after the
   dash (`013-18`, `D37-04`) matters.
4. **Fix the cause, not the symptom**, then rerun the right way (whole job?
   from a step? is the job re-runnable?).
5. **Write it down:** symptom, cause, fix, prevention.

`S` = system abend (hex), `U` = user abend (decimal, set by the program),
`JCL ERROR` = the job never ran, `CC` = it ran and finished with a return code.

## The five incidents

### 1. S0C7: data exception (`01-s0c7-bad-data.jcl`)

```bash
zlab job labs/06-abend-troubleshooting/01-s0c7-bad-data.jcl
```
```
IEF450I HERC01X RUN - ABEND S0C7 U0000
```

`0C7` = program check 7: decimal arithmetic on data that isn't valid packed
or zoned decimal. Nine times out of ten it's **bad input data**. Look at the
feed (`--dd SYSUT1` shows the in-stream input of step MKDATA): the balance
field (columns 29-37) of customer `200003` is `0012,500.`, text keyed into a
numeric field by an upstream system.

**Going deeper: find the failing COBOL statement from the dump.** This is
the skill that separates "I reran it" from "I know why". First get a listing
that maps code offsets to statements:

```bash
zlab job labs/06-abend-troubleshooting/06-compile-with-clist.jcl
zlab job labs/06-abend-troubleshooting/01-s0c7-bad-data.jcl --dd SYSUDUMP > dump.txt
```

From the dump (`SYSUDUMP`):

```
COMPLETION CODE      SYSTEM = 0C7
PSW AT ENTRY TO ABEND  078D1000 000A673A        ILC 6   INTC 0007
...
CDE
     9BC070  NCDE 00000000  RBP 0098EB88 NM CUSTRPT    EPA 000A5E00 ...
```

| Step | Value |
|---|---|
| `INTC 0007` = program interrupt 7, data exception | → S0C7 |
| PSW address = the *next* instruction | `000A673A` |
| minus `ILC 6` (length of the failing instruction) | `000A6734` |
| minus the program's entry point (`EPA` in the CDE for `CUSTRPT`) | `000A5E00` |
| = **offset into CUSTRPT** | **`X'934'`** |

Then the compiler's condensed listing (`--dd SYSPRINT` of the CLIST job):

```
 94      ADD        000924      95      ADD        00092E      96      MOVE       00093E
```

`X'934'` lies between `92E` (statement 95) and `93E` (statement 96), so the
failing statement is **95: `ADD CUST-BALANCE TO WS-TOTAL`**. The field
involved is `CUST-BALANCE`, which came from the input record. That's
what tells you to look at the data. (Your addresses may differ; the
arithmetic is the same.)

**Fix:** correct the record (or have the program validate numerics with
`IF CUST-BALANCE NUMERIC` and reject bad records to an error file. That's the
*prevention*), rerun. Incident scenario 5 makes you do this for real.

### 2. S806: module not found (`02-s806-not-found.jcl`)

```
IEF450I HERC01Y RUN - ABEND S806 U0000
```

The system searched for program `CUSTRPT` in `STEPLIB`/`JOBLIB`, the link
list and LPA, and didn't find it. Here the `STEPLIB DD` was removed. Other
causes: wrong program name, the link-edit never ran (or failed), or the wrong
load library in a promotion. **Fix:** add `//STEPLIB DD DSN=HERC01.ZLAB.LOADLIB,DISP=SHR`.

### 3. JCL ERROR: data set not found (`03-jcl-error-dsn.jcl`)

```
IEF212I HERC01J RUN CUSTIN - DATA SET NOT FOUND
IEF272I HERC01J RUN - STEP WAS NOT EXECUTED.
```

The job **never ran**. Allocation failed because the catalog has no
`HERC01.ZLAB.CUSTOMR.DATA` (typo). JCL errors are found in `JESYSMSG`/
`JESMSGLG` before any program runs. **Fix** the DSN and resubmit. Nothing ran,
so there's nothing to clean up.

### 4. S013-18: OPEN failed, member not found (`04-s013-member.jcl`)

```
IEC141I 013-18,IGG0191B,HERC01M,COPY,SYSUT1,192,TSO003,HERC01.ZLAB.JCL
```

Decode the `IEC141I` message: reason `18` (member not found), module,
job, **step**, **DD name**, unit, volume, data set. Allocation succeeded (the
library exists), but `OPEN` couldn't find member `NOSUCH`. Other common `S013`
reasons: `-20` (block size not a multiple of LRECL), `-34` (LRECL/BLKSIZE
missing). **Fix:** correct the member name.

### 5. SD37: out of space (`05-sd37-space.jcl`)

```
IEC031I D37-04,IFG0554T,HERC01D,GEN,OUT,291,WORK02,
IEF450I HERC01D GEN - ABEND SD37 U0000
```

- **D37**: primary space full and **no secondary** was coded
- **B37**: the data set used all its extents, or the volume is full
- **E37**: no more volumes, or (for a PDS) out of directory/space. Compress it (lab 03)

**Fix:** code a secondary (`SPACE=(TRK,(50,25))`), size it from the record
count, or use `RLSE` and a larger primary. **Prevention:** space estimates in
the design.

## Handover log template

```
02:14 HERC01X RUN S0C7. Bad balance '0012,500.' on cust 200003 in feed.
      Corrected with upstream's value, reran 02:40 CC 4. Asked upstream for
      input validation (PRB0001).
```

## Checkpoint

- [ ] For each abend you can name the step, the DD/data set, the cause and the fix without looking at the JCL comments
- [ ] You can explain S vs U abends and why a JCL ERROR needs no cleanup
- [ ] You worked out the failing instruction address from the PSW and ILC

## On real z/OS

Same codes, same messages. z/OS adds `IEA995I SYMPTOM DUMP OUTPUT` in the job
log (PSW, registers and the module/offset right there), **Abend-AID** or
**IBM Fault Analyzer** for COBOL-level reports, and `CEEDUMP` from Language
Environment. Look codes up in *z/OS MVS System Codes* and messages in *z/OS
MVS System Messages*, or with `zowe` and the LookAt service.

## Interview questions

- *S0C7. Walk me through it.*
- *What's the difference between S806 and a JCL error for a missing data set?*
- *B37 vs D37 vs E37?*
- *S0C4?* (protection exception: addressing storage you don't own, often a bad subscript or an uninitialised pointer)
