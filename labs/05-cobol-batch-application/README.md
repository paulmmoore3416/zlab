# Lab 05 — A COBOL batch application, from source to production run

> **Ticket:** *"Credit Control wants a nightly customer balance report that
> flags anyone over their $100,000 credit limit, and the job must tell the
> scheduler when that happens so the credit team gets paged."*

This is the full life cycle an application or production-support person owns:
**source library → compile → link-edit → load library → JCL that runs it →
return code that drives the next step.**

## You will learn

- Source (`FB 80`) vs load (`RECFM=U`) libraries
- Uploading source the modern way (z/OSMF REST = `zowe files upload`)
- Catalogued procedures (`COBUCL`) and overriding their DDs (`COB.SYSIN`, `LKED.SYSLMOD`)
- Reading a compiler listing for errors and warnings (`IKFnnnnI-W/E/S`)
- `STEPLIB`, program fetch, and how a program sets `RETURN-CODE`
- Using RC to control the flow (`COND=`)

## The program

[`CUSTRPT.cbl`](CUSTRPT.cbl) is written in COBOL-68 style for the MVT COBOL
compiler `IKFCBL00` on MVS 3.8 (no `END-IF`, paragraphs and periods). It:

- reads `CUSTIN` (80-byte customer records: ID, name, state, balance `9(7)V99`, last activity)
- writes a 133-byte report with ASA carriage control to `RPTOUT`
- flags balances over the limit and prints control totals
- sets `RETURN-CODE` to 4 when any customer is over the limit

## Do it

```bash
# 1. the two libraries every application team owns
zlab job labs/05-cobol-batch-application/01-setup-libraries.jcl

# 2. put the source in the source library (z/OSMF REST, like `zowe files upload`)
zlab put labs/05-cobol-batch-application/CUSTRPT.cbl 'HERC01.ZLAB.COBOL(CUSTRPT)'

# 3. compile + link-edit into HERC01.ZLAB.LOADLIB(CUSTRPT)
zlab job labs/05-cobol-batch-application/02-compile-link.jcl

# 4. run it and read the report
zlab job labs/05-cobol-batch-application/03-run.jcl --dd RPTOUT
```

Expected report (abridged):

```
 ZLAB CUSTOMER BALANCE REPORT    CUSTRPT
 CUST-ID  NAME                  ST       BALANCE     LAST ACT  FLAG
 100001   ACME MANUFACTURING    TX     12,505.00  20261115
 100003   CENTRAL HOSPITAL      TX    125,000.00  20261130  *OVER LMT*
 ...
 CUSTOMERS READ:          8
 OVER CREDIT LIMIT:       1
 TOTAL BALANCES:         319,060.18
```

and the job ends **`CC 0004`** with step `NOTIFY` executed: the RC from COBOL
drove the job's flow.

### Reading the compile

```bash
zlab job labs/05-cobol-batch-application/02-compile-link.jcl --dd SYSPRINT | grep -E 'IKF|ERROR'
```

`IEC130I SYSPUNCH DD STATEMENT MISSING` / `SYSLIB DD STATEMENT MISSING` in the
job log are informational (the procedure does not define them). Learn to
tell noise from signal: the step RC and `IKF` messages are the signal.

### Field notes from building this lab

These really happened while writing it, and they're worth knowing:

- `PARM.COB='LOAD,SUPMAP,SIZE=2048K,BUF=1024K,FLAGW'` on the same line as the
  `EXEC` ran past column 71 → `IEF629I INCORRECT USE OF APOSTROPHE` +
  `IEF621I EXPECTED CONTINUATION NOT RECEIVED`. Fix: continue on the next line.
- The first version compiled with `IKF4072I-W EXIT FROM PERFORMED PROCEDURE
  ASSUMED` (RC 4) because the performed paragraph ended in a conditional
  sentence. Fix: `PERFORM 1000-PROCESS THRU 1000-EXIT` with an `EXIT` paragraph:
  the classic structured-COBOL idiom.
- Running before the link-edit had worked gave **S806** (module not found).
  That's lab 06.

## Checkpoint

- [ ] Compile and link both `COND CODE 0000`
- [ ] Run ends `CC 0004`, `NOTIFY` ran, report shows exactly one `*OVER LMT*`
- [ ] You can explain why `NOTIFY` has `COND=(4,GT,RUN)`

## Break it, fix it

1. Introduce a syntax error (misspell `MOVE`) and recompile. Read the
   `IKF...-E` message and the line number it points to.
2. Change the limit to `VALUE 1000000.00`, recompile, rerun: the job should end
   `CC 0000` and `NOTIFY` should be skipped (`IEF272I ... NOT EXECUTED`).
3. Build the same program with GnuCOBOL inside the VM (`zlab ssh`, then
   `cobc -x -std=ibm CUSTRPT.cbl`): same language, different platform.

## On real z/OS

The compiler is Enterprise COBOL (`IGYCRCTL`) and the binder is `IEWBLINK`,
usually via procs `IGYWCL`/`IGYWCLG`; load libraries are PDSEs. The flow,
the DD overrides, `STEPLIB` and RC handling are identical. Code is edited in
ISPF or VS Code with Zowe Explorer, and often built by a pipeline (lab 12).

## Interview questions

- *What's in a load module and where does the system look for it?*
- *How does a COBOL program pass a return code to JCL?*
- *How would you investigate RC 4 from a compile?*
