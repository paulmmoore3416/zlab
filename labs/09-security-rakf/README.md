# Lab 09 — Security administration (RAKF ≈ RACF)

> **Change request CHG0042:** *"Lock `HERC01.ZLAB.*` down. Only administrators
> may change it; the new auditor (AUDITR1, group AUDITORS) may read it;
> nobody else may see it. Include test evidence and a back-out plan."*

TK5 ships **RAKF**, a free RACF-like security system that uses the same SAF
interface and **the same command syntax as RACF** (`ADDUSER`, `ADDSD`,
`PERMIT`, `LISTUSER`, `RDEFINE`...). The thinking is the same as RACF:
users, groups, profiles, UACC, access lists, least privilege.

## You will learn

- Users, groups, `SPECIAL` / `OPERATIONS` attributes
- Data set profiles: generic `HLQ.*`, `UACC`, access lists, levels `NONE < READ < UPDATE < ALTER`
- Reading a violation: **S913** abend + the security product's message
- Refreshing in-storage profiles (RACF: `SETROPTS RACLIST/GENERIC REFRESH`)
- Change discipline: evidence and back-out

## Do it

### 1. Look before you touch

```bash
zlab job labs/09-security-rakf/01-list-security.jcl --dd SYSTSPRT
```

`LISTUSER HERC01` shows `Authority= OPERATIONS, SPECIAL` and groups `ADMIN`,
`RAKFADM`. `LISTP *` shows every profile. Find `DATASET *` with
`UACC=READ`: by default anyone can read anything not otherwise protected.

### 2. See a violation

Submit as **HERC03**, a regular user:

```bash
ZOSMF_USER=HERC03 ZOSMF_PASS=PASS4U zlab job labs/09-security-rakf/02-violation-as-herc03.jcl
```

```
IEF142I HERC03V READ - STEP WAS EXECUTED - COND CODE 0000
IEC150I 913-38,IFG0194C,HERC03V,UPDATE,SYSUT2,191,TSO002,
IEC150I HERC01.ZLAB.CUSTOMER.DATA
IEF472I HERC03V UPDATE - COMPLETION CODE - SYSTEM=913 USER=0000
```

and on the console (`zlab console`) the security product explains:

```
RAKF0005 INVALID ATTEMPT TO ACCESS RESOURCE
RAKF000A  HERC03  ,HERC03V ,DATASET ,HERC01.ZLAB.CUSTOMER
```

On RACF the same event is `ICH408I USER(HERC03) ... INSUFFICIENT ACCESS
AUTHORITY ... ACCESS INTENT(UPDATE) ACCESS ALLOWED(READ)`. Read it the same way:
*who, what resource, what they wanted, what they were allowed*.

### 3. Implement the change

```bash
zlab job labs/09-security-rakf/03-protect-and-grant.jcl --dd SYSTSPRT
```

Inside, as RACF-style commands in batch TSO:

```
ADDUSER AUDITR1 PASSWORD(AUDIT26) DFLTGRP(AUDITORS)
ADDSD HERC01.ZLAB.* UACC(NONE)
PERMIT HERC01.ZLAB.* CLASS(DATASET) ID(ADMIN) ACCESS(ALTER)
PERMIT HERC01.ZLAB.* CLASS(DATASET) ID(AUDITORS) ACCESS(READ)
```

then the procedures `RAKFUSER` and `RAKFPROF` reload the tables into storage.
**Until you refresh, the change exists only on disk.** That's the single most
common "I changed it but it still doesn't work" in RACF land too. The `VERIFY`
step lists what is now actually enforced:

```
LISTP: Class=DATASET  Profile=HERC01.ZLAB.* UACC=NONE
       Access list:
       ADMIN    ALTER
       AUDITORS READ
```

### 4. Test evidence

```bash
ZOSMF_USER=AUDITR1 ZOSMF_PASS=AUDIT26 zlab job labs/09-security-rakf/05-read-as-user.jcl   # CC 0000
ZOSMF_USER=HERC03  ZOSMF_PASS=PASS4U  zlab job labs/09-security-rakf/05-read-as-user.jcl   # ABEND S913
```

### 5. Back out

```bash
zlab job labs/09-security-rakf/04-undo.jcl
ZOSMF_USER=HERC03 ZOSMF_PASS=PASS4U zlab job labs/09-security-rakf/05-read-as-user.jcl     # CC 0000 again
```

## Security field note: passwords on JOB cards

Look at `JESJCLIN` of any job you submitted through z/OSMF here:

```
//         NOTIFY=$MVSMF,USER=HERC01,PASSWORD=CUL8TR   BY MVSMF
```

Because MVS 3.8 has no user-ID propagation, mvsMF adds `USER=`/`PASSWORD=` to
your JOB card, and they end up **in the spool**, readable by anyone allowed to
browse that output. This is why real shops forbid passwords on JOB cards: z/OS
propagates the submitter's identity, and surrogate/`JESSPOOL` profiles control
who can read whose output. Spotting this kind of thing is part of the job.

## Checkpoint

- [ ] You can read an S913 and say who was denied what
- [ ] AUDITR1 reads, HERC03 can't, after the change; HERC03 reads again after back-out
- [ ] You know why a refresh is needed

## Break it, fix it

Do scenario 7 (`zlab scenario start 7`): a user is denied after a hardening
change, and you must grant *exactly* the approved access. The checker
fails you if you "fix" it by opening `UACC` to everyone.

## On real z/OS

RACF (or ACF2 / Top Secret). Same concepts plus: `ALTDSD`, `LISTDSD`,
`SEARCH`, `RLIST`, `SETROPTS`, discrete vs generic profiles, `WARNING` mode,
`AUDIT()`, and reporting with `IRRDBU00` + `ICETOOL`. IBM Z Xplore has
RACF challenges. Do them after this lab.

## Interview questions

- *A user gets S913 but says they have access. How do you troubleshoot?*
- *UACC vs access list vs ID(*)?*
- *Why give access to groups, not users?*
