# Lab 07 — Sort, GDGs and a production batch flow

> **Ticket:** *"Make the balance report part of the nightly cycle: sort the
> customer file by state and balance, keep the last three nights' extracts so
> we can rerun any of them, and let operations rerun yesterday's report
> without editing JCL."*

## You will learn

- The system **SORT** (`PGM=IERRCO00` here; DFSORT `PGM=SORT` on z/OS) and `SORT FIELDS=`
- **Generation Data Groups**: relative generations `(+1)`, `(0)`, `(-1)`, `LIMIT`, roll-off
- In-stream and catalogued **PROCs** with **symbolic parameters**
- `COND=` to chain steps; reading a multi-step job's flow

## Do it

```bash
zlab job labs/07-sort-gdg-batch-flow/01-define-gdg.jcl --dd SYSPRINT
for i in 1 2 3 4; do zlab job labs/07-sort-gdg-batch-flow/02-daily-cycle.jcl --quiet; done
zlab job labs/07-sort-gdg-batch-flow/03-proc-symbolics.jcl --dd SYSPRINT
```

`01-define-gdg.jcl` ends **`CC 0008` the first time** you run it: step
`SCRATCH` (IEHPROGM) has no old model DSCB to remove yet. Read the step
messages to confirm that's the only non-zero step. It's `CC 0000` on reruns.
Knowing *which* RC 8s are acceptable is a real operations skill.

The last job lists the GDG. After four nightly runs, only three generations
remain. The oldest rolled off and was scratched (`LIMIT(3) SCRATCH`):

```
NONVSAM ------- HERC01.ZLAB.DAILY.G0002V00
NONVSAM ------- HERC01.ZLAB.DAILY.G0003V00
NONVSAM ------- HERC01.ZLAB.DAILY.G0004V00
```

### How the pieces fit

- **SORT** reads `SORTIN`, writes `SORTOUT`, needs work space (`SORTWKnn`).
  `SORT FIELDS=(27,2,CH,A,29,9,ZD,D)` = state ascending (characters), then
  balance descending (zoned decimal).
- `SORTOUT DD DSN=HERC01.ZLAB.DAILY(+1),DISP=(NEW,CATLG)` creates the *next*
  generation. In the **same job** it's still called `(+1)`; that's why
  step `REPORT` reads `(+1)` too. In the next job it becomes `(0)`.
- `03-proc-symbolics.jcl` defines `PROC CUSTRUN GEN='0',HLQ='HERC01.ZLAB'`
  and runs it twice: `EXEC CUSTRUN` (today) and `EXEC CUSTRUN,GEN='-1'`
  (yesterday). One procedure serves every rerun, and nobody edits production JCL at 3 a.m.

### Field note: the model DSCB

On the first try the sort step failed with
`IEF218I ... PATTERN DSCB RECORD NOT FOUND IN VTOC`. MVS 3.8 needs a **model
DSCB**, an empty uncataloged data set named like the GDG base on the user
catalog's volume, to supply DCB attributes for new generations. `01-define-gdg.jcl`
creates it with `IEFBR14` (`DISP=(NEW,KEEP)`, `SPACE=(TRK,0)`). On z/OS with
SMS this is gone: you give DCB attributes or a `DATACLAS` on the DD.

Two more things that job teaches:

- **A GDG base can't be deleted while it has generations.** The cleanup uses
  IDCAMS with a generic name, `DELETE HERC01.ZLAB.DAILY.* NONVSAM`, then
  deletes the base.
- **IEHPROGM `SCRATCH`** removes the uncataloged model DSCB from a specific volume.

## Checkpoint

- [ ] Three generations exist; G0001 is gone
- [ ] `TODAY` and `YESTRDAY` both ran; their reports differ only if the data changed
- [ ] You can say what `(0)`, `(+1)` and `(-1)` resolve to at any moment

## Break it, fix it

1. Make step `SORT` fail (misspell the `SORTIN` data set name). Does `REPORT`
   run? Was a new generation created? (`COND`, and `DISP=(NEW,CATLG,DELETE)`'s
   third value.)
2. Rerun "Tuesday's" report: which relative number is it today?
3. Change `LIMIT(3)` to `LIMIT(5)` with `IDCAMS ALTER ... LIMIT(5)` and check
   that history grows.

## On real z/OS

`PGM=SORT` is DFSORT (or Syncsort) with far more power: `INCLUDE/OMIT`,
`OUTREC`, `ICETOOL`. Production flows are run by a scheduler (IBM Workload
Scheduler/TWS, Control-M, CA-7) that tracks dependencies and reruns. You'll
also see `IF (STEP.RC > 4) THEN` instead of `COND`.

## Interview questions

- *How do you rerun yesterday's job when it created a GDG generation?*
- *What happens to a new generation if the step abends?*
- *Why use PROCs with symbolics?*
