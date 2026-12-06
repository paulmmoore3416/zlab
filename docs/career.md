# Using zlab to get a mainframe job

Entry-level mainframe roles (*operator, operations analyst, production
support, junior systems programmer, z/OS administrator*) mostly test whether you
**understand batch, JCL, JES2, the console, abends, data sets and security,
and whether you can stay calm and methodical when something breaks.** zlab
is built around exactly that list.

## Skills matrix: job posting → where you practised it

| Typical requirement | zlab | IBM Z Xplore |
|---|---|---|
| JCL: read, write, debug | labs 02, 03, 05, 07 | Fundamentals |
| JES2: job flow, classes, initiators, output | labs 02, 08; scenarios 1, 3, 6 | — |
| MVS operator commands / console | labs 08, 11; scenarios 1-4, 6 | — |
| Abend analysis (S0C7, S806, Sx37, S913…) | lab 06; scenario 5 | Advanced (COBOL) |
| Data set management, catalogs, VTOC | labs 03, 10 | Fundamentals |
| VSAM / IDCAMS | lab 04 | Advanced |
| COBOL batch: compile, link, run | lab 05 | Advanced |
| IPL / shutdown / maintenance windows | lab 11 | — |
| DASD / storage administration | lab 10 | — |
| RACF / security administration | lab 09; scenario 7 | RACF basics on your own ID |
| REXX automation | lab 12 | Advanced |
| z/OSMF, Zowe, DevOps, CI | lab 12, this repo's CI | Fundamentals (VS Code/Zowe) |
| USS, Python, Ansible, Db2 | — | Fundamentals / Advanced / Extended |
| Incident management, ticket notes | lab 13 | — |

## Résumé wording: specific and honest

Say what it is (an emulated MVS 3.8J system plus IBM Z Xplore), then say
what you *did*. Interviewers respect precision and catch exaggeration.

> **Mainframe operations lab (MVS 3.8J on Hercules + IBM Z Xplore z/OS)**
> - Operated an emulated MVS system end to end: IPL, orderly shutdown
>   (SHUTNOW/$PJES2/Z EOD/QUIESCE), JES2 initiator and class management, started tasks.
> - Diagnosed and resolved 7 simulated production incidents (data set contention,
>   held/drained work, S0C7 bad input data, security denial) with written incident notes.
> - Wrote and debugged JCL for IDCAMS/VSAM, IEBCOPY, SORT and GDG batch flows;
>   built and ran a COBOL batch report using RC-driven job control.
> - Administered RACF-style security (users, groups, data set profiles, PERMIT,
>   refresh, back-out) and added a DASD volume persisted through PARMLIB VATLST.
> - Automated job submission and checks with z/OSMF REST, Zowe CLI and REXX.
> - Earned IBM Z Xplore badges: *(list them)*.

If you extend the repo (a new scenario, a better check), link the commit.

## In the interview

Have three stories ready, in **situation → what I saw → what I did → result**
form. zlab gives you real ones:

1. *The console that ignored commands* (field note 1): diagnosing from
   process trees and file descriptors that Hercules was reading from a pipe
   nobody wrote to, caused by a CRLF in a config file.
2. *The backup that wasn't* (field note 8): EXPORT reported success; only
   testing the IMPORT showed it was unusable. "I always test the restore."
3. *The incident with a constraint*: scenario 3 (run payroll exactly once) or
   7 (grant least privilege), and why the obvious fix was wrong.

Be ready to whiteboard: JES2 job flow, master catalog → alias → user catalog,
the orderly shutdown sequence, and how you'd attack an S0C7.

## Next steps that employers recognise

- **IBM Z Xplore** badges (free); IBM uses them for its Z career fairs
- IBM Training / IBM SkillsBuild z/OS learning paths and their badges
- Open Mainframe Project: **Zowe** and the **COBOL Programming Course**
  (github.com/openmainframeproject/cobol-programming-course)
- Watch for IBM Z apprenticeships and the IBM Z Virtual Career Fairs that
  Z Xplore badges qualify you for (Z Xplore replaced the older *Master the Mainframe* contest)

## Showing this repository

- Pin it on your GitHub profile; keep your **incident notes** (lab 13) in your fork.
- Record a 3-minute screencast: `zlab up`, a console tour, one scenario from
  ticket to `PASS`, and a Zowe CLI call. Put the link at the top of your README fork.
