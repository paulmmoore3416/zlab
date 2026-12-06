# Field notes: problems hit while building zlab

Every one of these really happened during development, on this system. They're
kept because diagnosing them is the actual job: read the message, find the
cause, fix it properly, write it down.

| # | Symptom | Cause | Fix | Lab |
|---|---|---|---|---|
| 1 | Hercules console accepted typed commands but nothing ever happened | TK5's `unattended/mode` file contains `CONSOLE\r\n` (Windows CRLF). `./mvs` compares it to `CONSOLE`, fails, and silently starts Hercules in **daemon mode** with stdin on an unused pipe | `tools/mvs-start` rewrites the file with a Unix newline before `./mvs` | 11 |
| 2 | Hercules crashed with `+++ OOPS +++` while defining 3705 devices | starting the binary directly with `-o logfile` and absolute library paths instead of via TK5's script | start through TK5's own `mvs` script (correct env), log via its redirection | 11 |
| 3 | `F BSPPILOT,SHUTNOW` → `BSPPILOT - Script processor already active / This request ignored` | shutdown requested while the IPL automation was still running | wait for `MVS038J ... initialization complete` before shutting down | 11 |
| 4 | `IEF629I INCORRECT USE OF APOSTROPHE` + `IEF621I EXPECTED CONTINUATION NOT RECEIVED` | `PARM.COB='...'` ran past column 71; column 72 is the continuation column | split the statement; `zosmf.py job` now lints column 71 | 02, 05 |
| 5 | Same JOB card error from a *program*-generated job | inserting `TYPRUN=HOLD` into line 1 pushed it past column 71 (and the JES job number overlaid it) | insert on the continuation line | 13 |
| 6 | `IKF4072I-W EXIT FROM PERFORMED PROCEDURE ASSUMED`, compile RC 4 | performed paragraph ended with a conditional sentence (`READ ... AT END`) | `PERFORM x THRU x-EXIT` + `x-EXIT. EXIT.` | 05 |
| 7 | `IDC3025I INSUFFICIENT SUBALLOCATION DATA SPACE` on `DEFINE CLUSTER` | MVS 3.8 VSAM sub-allocates from catalog-owned VSAM space by default | `UNIQUE` | 04 |
| 8 | `EXPORT` said `PORTABLE DATA SET CREATED SUCCESSFULLY`, `IMPORT` said `IDC3606I PORTABILITY DATA SET IN ERROR` | export data set allocated without `BLKSIZE` | `DCB=(BLKSIZE=6233)`. **Always test the restore.** | 04 |
| 9 | `IEF218I PATTERN DSCB RECORD NOT FOUND IN VTOC` creating a GDG generation | MVS 3.8 needs a model DSCB on the catalog volume | create one with IEFBR14 `DISP=(NEW,KEEP)` on TSO001 | 07 |
| 10 | GDG cleanup step RC 8 every time | IKJEFT01 returned the highest RC of all TSO commands (not the last) | IDCAMS generic delete `HLQ.GDG.*` + `SET MAXCC=0` | 07 |
| 11 | `IEH106I UNAVAILABLE DEVICE TYPE OR VOLUME` from IEHLIST | IEHLIST needs `VOL=device=serial` and a DD for that volume; the data set's volume varies | TSO `LISTDS` in batch, or name a fixed volume | 03 |
| 12 | REXX job: RC 0, no output at all | the exec's first line `/* REXX */` started in column 1, and `/*` ends `DD *` data | `DD DATA,DLM=@@` | 12 |
| 13 | new 3390 from `dasdinit`: `IEC603I VTOC ERRORS MAY EXIST`, allocations JCL-error | `dasdinit`'s VTOC isn't usable by MVS 3.8 DADSM | build the volume with `dasdload` (proper VTOC; MVS converts it: `IEC604I VTOC CONVERT ROUTINE ENTERED`) | 10 |
| 14 | `ICK30712I DEVICE TYPE VERIFICATION FAILED` | ICKDSF 6.0 predates the 3390 | see 13 | 10 |
| 15 | ICKDSF on a 3380: `ICK21000I ALTERNATE TRACK ... UNRECOVERABLE` | image created without alternate cylinders | `dasdinit -a` | 10 |
| 16 | Job owner's password visible in the spool (`JESJCLIN`) | mvsMF adds `USER=/PASSWORD=` to JOB cards (MVS 3.8 has no ID propagation) | awareness: this is why passwords on JOB cards are banned in real shops | 09 |
| 17 | z/OSMF console API returned only the first line of `D U` | mvsMF `restconsoles` returns the first response line for multi-line messages | `mvscmd` reads the Hercules log instead | 08 |
| 18 | `$TI1,C=Z` → `$HASP000 I1,C=Z INVALID OPERAND` | this JES2 level takes classes positionally | `$TI1,Z` (z/OS: `$T I1,CLASS=Z`) | 08, 13 |
| 19 | Two scenarios' jobs "already ran" before the scenario started | job names collided with lab jobs (`HERC01P`, `HERC01B`) | unique job names; check by JES job ID, not name | 13 |
