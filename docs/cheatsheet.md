# zlab cheat sheet

Every command below was run on this system. Run MVS commands from the panel
(`zlab console`, prefix `/`) or one at a time with `zlab oper '...'`.

## Logons

| Who | Password | Authority |
|---|---|---|
| `HERC01` | `CUL8TR` | SPECIAL + OPERATIONS, RAKF admin (use for labs) |
| `HERC02` | `CUL8TR` | OPERATIONS, not RAKF admin |
| `HERC03`, `HERC04` | `PASS4U` | regular users |
| `IBMUSER` | `IBMPASS` | recovery only |

## Ports (all bound to 127.0.0.1)

| Port | Service |
|---|---|
| 3270 | TN3270: TSO/ISPF and the system console screens |
| 8080 | HTTPD + mvsMF: z/OSMF REST API (`/zosmf/...`), Zowe |
| 8038 | Hercules web console |
| 2121 | FTPD |
| 3505 | card reader (ASCII JCL in → job) |
| 2222 | SSH into the Ubuntu VM |

## Display

```
D A,L              active jobs, STCs, TSO users
D T                time
D U,DASD,ONLINE    online disks + VOLSTATE        D U,DASD,OFFLINE
D U,,,193,1        one device
D R,L              outstanding replies (WTORs)
$DA                JES2: executing jobs
$DI                initiators + classes           $DI1
$DQ                queue counts
$DU,PRT1           printer 1
```

## Control

```
S proc             start a started task (S FTPD)     P proc   stop it
F BSPPILOT,SHUTNOW modify (TK5 shutdown automation)
C jobname          cancel (S222)        C jobname,DUMP (S122)
$HJnn / $AJnn      hold / release job nn             $PJnn  purge
$PI / $SI          drain / start all initiators      $PI1 / $SI1
$TI1,AB            initiator 1 selects classes A,B   (z/OS: $T I1,CLASS=AB)
V 193,ONLINE       vary a device online / OFFLINE
M 193,VOL=(SL,ZLAB01),USE=STORAGE   mount attributes
R nn,text          reply to WTOR nn
```

## Shutdown / IPL (lab 11)

```
F BSPPILOT,SHUTNOW → $HASP099 → $PJES2 → $HASP085 → Z EOD → IEE334I → QUIESCE
Hercules: stopall, sysclear, exit             (automated: zlab shutdown)
zlab ipl                                      IPL from 390 (TK5RES)
```

## Hercules commands (no slash: this is the "hardware")

```
devlist [cuu]      devices            attach cuu type file   detach cuu
ipl 390            IPL                stopall / start        CPUs
```

## Abends and messages

| Code | Meaning | First place to look |
|---|---|---|
| S0C7 | data exception: bad packed/zoned data | input data; PSW/ILC in SYSUDUMP |
| S0C4 | protection exception | subscripts, pointers, linkage |
| S806 | module not found | STEPLIB/JOBLIB, program name, link-edit |
| S013-xx | OPEN failed (18 = member not found, 20 = BLKSIZE/LRECL) | `IEC141I` names step, DD, DSN |
| SB37 / SD37 / SE37 | out of space (extents / no secondary / volumes or PDS) | `IEC030I/031I/032I`, SPACE= |
| S913-38 | security: not authorized | RAKF/RACF message on console |
| S222 / S122 | operator cancel / cancel with dump | console log |
| S322 | CPU time limit | TIME=, loops |
| JCL ERROR | job never ran | `JESYSMSG`: `IEF212I` (DSN not found), `IEF6xxI` (syntax) |
| `IEF099I` | job waiting for data sets | `IEF863I` names them; who holds them? |

## z/OSMF and Zowe

```bash
zlab job F.jcl --dd SYSPRINT        zlab sub 'HERC01.ZLAB.JCL(NIGHTLY)'
zlab jobs 'HERC01*'                 zlab spool HERC01R JOB00025 --dd RPTOUT
zlab put a.cbl 'HLQ.SRC(MEM)'       zlab cat 'SYS1.PARMLIB(IEASYS00)'
zlab ds 'HERC01.*'                  zlab members SYS2.PROCLIB

zowe zosmf check status
zowe zos-files list data-set "HERC01.*"
zowe zos-jobs submit local-file job.jcl --wait-for-output
zowe zos-jobs list jobs --owner "*" --prefix "HERC01*"
zowe zos-console issue command "D A,L"
```

## TSO (READY prompt / batch IKJEFT01)

```
LISTDS 'dsn' MEMBERS STATUS      LISTCAT LEVEL(HERC01)
DELETE 'dsn'                     SUBMIT 'dsn(mem)'
LISTUSER HERC   LISTP *          ADDSD / PERMIT / ADDUSER (needs SPECIAL)
```
