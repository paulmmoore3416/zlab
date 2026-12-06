# Lab 13 — Capstone: on-call incident response

You've learned the pieces. Now you're on call. `zscenario` breaks the system
the way production breaks, gives you a ticket, and **checks whether you
fixed it properly**: not just that the symptom went away, but that you didn't
cause collateral damage (resubmitting a payroll job, opening security to
everyone, stopping other work).

```bash
zlab labs-setup            # once: creates the data/programs scenarios use
zlab scenario list
zlab scenario start 1      # read the ticket, then work it
zlab scenario hint 1       # hint 1; `hint 1 2` and `hint 1 3` get more specific
zlab scenario check 1      # PASS/FAIL per acceptance criterion
zlab scenario reset 1      # give up / clean up
```

| # | Sev | Ticket | Skills |
|---|---|---|---|
| 1 | P2 | Batch jobs stuck "awaiting execution" | `$DI`, `$DQ`, initiators, `$SI` |
| 2 | P2 | Billing job hangs, produces nothing | `IEF099I`/`IEF863I` data set contention, `D A,L`, cancel with least damage |
| 3 | P3 | Payroll job never ran, **must run exactly once** | spool investigation, held jobs, `$AJ` (don't resubmit!) |
| 4 | P3 | Inbound file transfers refused | started tasks, `D A,L`, `S FTPD`, verifying a port |
| 5 | P2 | Nightly report abended S0C7, due by 08:00 | abend analysis, fixing data, rerun from a JCL library |
| 6 | P2 | CLASS=A jobs don't start after a change | change-induced incident, initiator classes, `$TI` |
| 7 | P3 | User denied access (S913) after hardening | least-privilege `PERMIT`, refresh, test evidence |

Every scenario was verified by [`tests/scenarios.sh`](../../tests/scenarios.sh):
start → `check` must fail → apply the reference fix → `check` must pass.

## How to work an incident (do this every time)

1. **Read the ticket twice.** What's the business impact and deadline?
   What are you *not* allowed to do?
2. **Observe before acting.** `D A,L`, `$DA`, `$DI`, `$DQ`, `D R,L`, the job's
   output, the console log. Write down what you see.
3. **Form a hypothesis** and test it with a display command before changing anything.
4. **Fix with the least blast radius.** Cancel one job, not an initiator;
   grant one user, not UACC.
5. **Verify** the business outcome (the job completed, the port listens, the
   user can read), then run `zscenario check`.
6. **Write the incident note:**

```
INC0104377  Billing HERC01BL hung (P2)
Symptom : HERC01BL executing 40 min, no CPU, no output.
Cause   : waiting on HERC01.ZLAB.CUSTOMER.DATA (IEF099I/IEF863I) held
          DISP=OLD by runaway job HERC01L (looping BREXX extract).
Fix     : C HERC01L (S222) 17:03; HERC01BL resumed and ended CC 0004.
Prevent : HERC01L to use DISP=SHR; add TIME= limit; owner notified (PRB0007).
```

Keep your notes in `labs/13-incident-response-capstone/my-incidents.md`. A
folder of well-written incident notes is a strong thing to show in an
interview.

## Make your own scenario

Scenarios are small Python classes in [`tools/zscenario`](../../tools/zscenario)
with `start()`, `check()` and `reset()`. Ideas: a full spool, a looping job
with no data set (CPU only: find it with `D A,L` and its CPU time), a
`TIME=` S322, a TSO user who can't log on because `TSO` is down, a
volume varied offline under a job. Add the reference fix to
`tests/scenarios.sh` and send a pull request.
