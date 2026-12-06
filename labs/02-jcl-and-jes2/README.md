# Lab 02 — JCL and JES2: your first batch jobs

> **Ticket:** *"New analyst starting Monday needs a working area: a sequential
> customer file and a JCL library under `HERC01.ZLAB`. Load the customer
> extract and show me it's there."*

Batch is still what most mainframes do all night: a scheduler submits jobs,
JES2 queues and runs them, and operators read return codes in the morning.
This lab is the foundation for everything after it.

## You will learn

- The three JCL statements that matter: `JOB`, `EXEC`, `DD`
- How JES2 moves a job: input queue → initiator → execution → output queue
- `DISP=(status,normal-end,abnormal-end)` and why it is the #1 source of JCL errors
- `DCB` attributes: `RECFM`, `LRECL`, `BLKSIZE`, `DSORG`
- Return codes (`COND CODE 0000`), and how to read a job log
- Making jobs **re-runnable** (every production job must be)

## Concepts in 90 seconds

```
//HERC01A  JOB (ZLAB),'ALLOCATE DATASETS',CLASS=A,MSGCLASS=X   <- who/where/how
//ALLOC    EXEC PGM=IEFBR14                                     <- run a program
//CUSTDATA DD DSN=HERC01.ZLAB.CUSTOMER.DATA,DISP=(NEW,CATLG,DELETE),  <- a file
```

- **Columns matter.** Statements start with `//` in 1-2, name in 3-10, and
  nothing may pass **column 71**; column 72 is the continuation column. (zlab's
  `job` command refuses JCL that breaks this, because MVS gives you a confusing
  `IEF629I`/`IEF621I` instead.)
- `CLASS=A` picks the **job class**: which initiators may run it.
- `MSGCLASS=X` puts the job log in a **held** output class you can read with
  SDSF/z/OSMF instead of printing it.
- `IEFBR14` is a program that does nothing: allocation (the `DD` statements)
  is done by the system *before* the program runs, so `IEFBR14` + `DD` = create
  a data set.

## Do it

```bash
zlab job labs/02-jcl-and-jes2/01-allocate.jcl
```

Expected:

```
Submitted HERC01A JOB00004
HERC01A JOB00004 ended: CC 0000
  IEF142I HERC01A CLEANUP - STEP WAS EXECUTED - COND CODE 0000
  IEF142I HERC01A ALLOC - STEP WAS EXECUTED - COND CODE 0000
```

Read the whole job log once, top to bottom. It's long, but these are the lines
operators look at every day:

```bash
zlab job labs/02-jcl-and-jes2/01-allocate.jcl --dd JESYSMSG
```

| Message | Meaning |
|---|---|
| `IEF236I ALLOC. FOR HERC01A ALLOC` | allocation for step ALLOC begins |
| `IEF237I 191 ALLOCATED TO CUSTDATA` | DD CUSTDATA got the disk at address 191 |
| `IEF142I ... COND CODE 0000` | the step's return code |
| `IEF285I HERC01.ZLAB.CUSTOMER.DATA CATALOGED` | the `DISP` normal-end action was applied |
| `IEF373I / IEF374I` | step start/stop times and CPU used |

Now load the data and print it back:

```bash
zlab job labs/02-jcl-and-jes2/02-load-and-print.jcl --dd SYSUT2
```

`IEBGENER` copies `SYSUT1` to `SYSUT2`. The first step loads in-stream
records (`DD *`) into the data set; the second prints it to SYSOUT. Notice
`COND=(0,NE)` on step `PRINT`: *skip this step if 0 is not equal to any
previous return code*. COND reads backwards; read it out loud until it sticks.

### Watch JES2 while it happens

Open the console in a second terminal (`zlab console`) and submit again. You
will see the life of a job:

```
$HASP100 HERC01B  ON INTRDR                 <- read in (internal reader)
$HASP373 HERC01B  STARTED - INIT  1 - CLASS A
IEF403I HERC01B - STARTED
$HASP395 HERC01B  ENDED
```

Then ask JES2 about its queues:

```
zlab oper '$DA'     # active jobs
zlab oper '$DQ'     # queue counts by class
zlab oper '$DI'     # initiators and the classes they select
zlab jobs 'HERC01*' # the z/OSMF view of the same spool
```

## Checkpoint

- [ ] `zlab ds 'HERC01.ZLAB.*'` lists `HERC01.ZLAB.CUSTOMER.DATA` (PS, FB 80) and `HERC01.ZLAB.JCL` (PO)
- [ ] You can explain each subparameter of `DISP=(NEW,CATLG,DELETE)`
- [ ] You can say why the job can be run twice without a `DUPLICATE NAME` JCL error

## Break it, fix it

1. Remove the `CLEANUP` step and run `01-allocate.jcl` again. Surprise: no
   JCL error, the job ends **CC 0000**. Now read `JESYSMSG`:

   ```
   IEF237I 192  ALLOCATED TO CUSTDATA
   IEF287I   HERC01.ZLAB.CUSTOMER.DATA     NOT CATLGD  2
   ```

   MVS created a *second* data set with the same name on another volume
   (TSO003), and couldn't catalog it because the catalog already points to the
   first one on TSO002. You now have an orphan that only shows up in a VTOC
   listing. "RC 0" doesn't mean "nothing went wrong". Read the messages.
   Clean up with IEHPROGM `SCRATCH DSNAME=...,VOL=3390=TSO003` (check the
   volume in *your* `IEF237I` line first, and don't scratch the cataloged one!).
2. Allocate a data set with `LRECL=81` but keep `BLKSIZE=3120`. Allocation
   succeeds, because IEFBR14 never opens the file. Now copy data into it
   with IEBGENER: `IEB311I CONFLICTING DCB PARAMETERS`, RC 12. For `RECFM=FB`,
   `BLKSIZE` must be a multiple of `LRECL`; errors like this surface at
   **OPEN**, not at allocation.
3. Let a statement run into column 72 and submit with `--force` to see the
   error MVS gives you.

## On real z/OS

The JCL is the same. z/OS adds `IF/THEN/ELSE/ENDIF` (much easier than `COND`),
SMS chooses volumes and attributes for you (`DATACLAS`/`STORCLAS`), and
`BLKSIZE=0` lets the system pick the optimal block size. You will also use
`SET` symbols, `JCLLIB ORDER=`, and `INCLUDE` members.

## Interview questions this lab prepares you for

- *What's the difference between `DISP=SHR` and `DISP=OLD`?* (shared vs exclusive ENQ)
- *A job ended `COND CODE 0004`. Is that a failure?* (depends on the program: RC 4 is usually a warning)
- *How do you make a job re-runnable?*
- *What is an initiator?*
