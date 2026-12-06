# Lab 14 — Bridge to modern z/OS (IBM Z Xplore)

zlab runs MVS 3.8J, the public-domain ancestor of z/OS, because it's the only
MVS you can legally run on your own machine for free. Most of what you
practised carries over unchanged. Some of it doesn't exist on z/OS any more,
and z/OS has a lot this system never had. This lab closes the gap on a real
z/OS system: **IBM Z Xplore** (free, by IBM, with digital badges).

## What transfers 1:1

JCL · JES2 concepts and most commands · return codes and abend codes ·
IDCAMS/VSAM · IEBGENER/IEBCOPY/IEFBR14 · catalogs and aliases · VTOC ·
operator console commands (`D A,L`, `C`, `S`, `P`, `V`, `M`, `R`) · COBOL batch
structure · RACF *concepts and command syntax* · z/OSMF REST and Zowe ·
REXX · incident discipline.

## What's different or new on z/OS

| Area | zlab (MVS 3.8J) | z/OS |
|---|---|---|
| Addressing | 24-bit, 16 MB | 64-bit, terabytes |
| Storage mgmt | `UNIT=`, `VOL=SER`, VATLST | **DFSMS**: SMS classes, ACS routines, storage groups, PDSE |
| Security | RAKF (RACF-like) | **RACF** / ACF2 / Top Secret, SETROPTS, `IRRDBU00` |
| UNIX | none | **z/OS UNIX System Services** (USS), zFS, `ssh`, `bash`, Python, Java |
| Spool UI | z/OSMF REST, console | **SDSF** (`DA`, `ST`, `O`, `LOG`), z/OSMF |
| JCL | `COND` only | `IF/THEN/ELSE`, `JCLLIB`, `SET`, `INCLUDE`, `EXPORT SYMLIST` |
| Compiler | MVT COBOL (COBOL-68) | Enterprise COBOL 6 (COBOL 2014 features, JSON/XML) |
| Config | PARMLIB + sysgen | PARMLIB + **HCD/IODF**, dynamic changes |
| Middleware | none | **CICS, Db2, IMS, MQ** |
| Scale | one CPU | Parallel Sysplex, WLM, GDPS |

## Do it: IBM Z Xplore

1. Read about it at https://www.ibm.com/z/resources/zxplore and sign up at
   **https://ibmzxplore.ibm.com/** (no cost, no prior knowledge required). You
   get a user ID on a real z/OS system.
2. Set up **VS Code** as the onboarding describes (Zowe Explorer is the usual
   extension), or use the Zowe CLI already in the zlab VM.
3. Work through IBM's levels: **Fundamentals and concepts** (data sets, JCL,
   Python, USS), **Advanced** (REXX, COBOL, VSAM, Db2, ...), **Extended**
   (TSO/ISPF, Node.js, Ansible, ML, ...). They award digital badges, which IBM
   says qualify you for IBM Z Virtual Career Fairs.

### Use the same Zowe CLI against both systems

Inside the VM (`zlab ssh`), add a second profile next to `zlab`:

```bash
zowe config set profiles.xplore.type zosmf
zowe config set profiles.xplore.properties.host  <host from your Xplore welcome email>
zowe config set profiles.xplore.properties.port  <port from the email>
zowe config set profiles.xplore.properties.rejectUnauthorized false
zowe config set profiles.xplore.properties.user  Z12345
# password is prompted and stored securely

zowe zos-jobs list jobs --zosmf-p zlab      # your laptop mainframe
zowe zos-jobs list jobs --zosmf-p xplore    # IBM's z/OS
```

Then repeat what you did here, on z/OS:

| zlab lab | Do it again on z/OS |
|---|---|
| 02/03 JCL, data sets | allocate with `DATACLAS`, browse in ISPF 3.4 / Zowe Explorer, use `IF/THEN` |
| 04 VSAM | same IDCAMS job; look at the SMS-assigned volume |
| 05 COBOL | compile with `IGYWCL`, run; compare listings |
| 06 abends | force an S0C7; find `IEA995I SYMPTOM DUMP` and `CEEDUMP` |
| 08 console | SDSF `DA`, `ST`, `LOG`; `/D A,L` from SDSF (if permitted) |
| 09 security | `LISTUSER`, `LISTDSD`, `SEARCH` on your own profiles |
| 12 automation | Xplore's Zowe CLI + Ansible challenges |

> Note: Z Xplore gives you a normal user, not operator or sysprog authority.
> zlab is where you practise IPLs, initiators, volumes and security admin;
> Xplore is where you prove you know the modern tooling. Use both.

## Put it on your résumé

See [docs/career.md](../../docs/career.md) for wording that's honest about
what this is (emulated MVS 3.8J + IBM Z Xplore) and still shows real skill.
