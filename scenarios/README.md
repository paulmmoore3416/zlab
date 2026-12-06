# scenarios/

JCL and data used by the incident simulator (`tools/zscenario`, lab 13).
Don't read these before you've worked the scenarios: they give the answers away.

| File | Used by |
|---|---|
| `hello.jcl` (HERC01T) | 1, 6: the job that must run once the queue is fixed |
| `loop.jcl` (HERC01L) | 2: a runaway job holding the customer file `DISP=OLD` |
| `billing.jcl` (HERC01BL) | 2: the victim waiting for the data set |
| `payroll.jcl` (HERC01PY) | 3: submitted with `TYPRUN=HOLD` |
| `feed-*.{jcl,txt}`, `nightly.jcl` (HERC01NB) | 5: bad upstream feed, S0C7 |
| `read-cust.jcl`, `update-cust.jcl` | 7: access checks run as HERC03/HERC04 |
