# Lab 12 — Automation: REXX, z/OSMF REST and Zowe

> **Ticket:** *"Ops wants a daily balance summary by state without a new COBOL
> program, and the dev team wants to submit and check jobs from their laptops
> and CI pipeline instead of a 3270 screen."*

Modern mainframe teams automate. On z/OS that means **REXX** on the host,
and **z/OSMF REST APIs + Zowe** from everywhere else. zlab gives you both,
and the Zowe commands you learn here are the ones you'll use against IBM Z
Xplore and at work.

## You will learn

- REXX in batch: `EXECIO` to read files, stems, `PARSE`/`SUBSTR`, arithmetic
- JCL in-stream gotcha: `DD DATA,DLM=` for data containing `/*`
- z/OSMF REST: jobs (`/zosmf/restjobs`), files (`/zosmf/restfiles`), console (`/zosmf/restconsoles`)
- **Zowe CLI** profiles and the core commands
- Turning operational checks into scripts

## 1. REXX in batch

```bash
zlab job labs/12-rexx-and-zowe-automation/01-rexx-batch.jcl --dd STDOUT
```

```
STATE  CUSTOMERS        BALANCE
TX             3      142506.25
OK             2       99202.93
LA             2       74201.00
KS             1        3150.00
8 records read on 06/12/2026 17:03:05
```

**Field note:** the first version of this job printed *nothing*, with RC 0.
The exec begins `/* REXX ...`, and in JCL a `/*` in columns 1-2 ends
in-stream `DD *` data. The exec was truncated to zero lines. The fix is
`//RXRUN DD DATA,DLM=@@` and ending the data with `@@`. Silent truncation like
this is the kind of failure that costs people a night.

## 2. z/OSMF REST with nothing but curl

Everything `zlab job` does is plain HTTP. Try it from the host (MVS listens on
`localhost:8080`, forwarded from the VM):

```bash
curl -s -u HERC01:CUL8TR http://localhost:8080/zosmf/info
curl -s -u HERC01:CUL8TR "http://localhost:8080/zosmf/restjobs/jobs?owner=*&prefix=HERC01*"
curl -s -u HERC01:CUL8TR -X PUT -H 'Content-Type: application/json' \
     -d '{"cmd":"D T"}' http://localhost:8080/zosmf/restconsoles/consoles/defcn
```

Read [`tools/zosmf.py`](../../tools/zosmf.py). It's under 250 lines of
standard-library Python and shows submit, poll, spool retrieval, data set
upload and console commands. It also sends `X-CSRF-ZOSMF-HEADER`, which real
z/OSMF requires.

## 3. Zowe CLI

Zowe is the Open Mainframe Project's CLI and VS Code extension. The VM has it
installed with a profile called `zlab` pointing at the local system:

```bash
zlab ssh
zowe zosmf check status
zowe zos-files list data-set "HERC01.ZLAB.*"
zowe zos-files download data-set "HERC01.ZLAB.COBOL(CUSTRPT)" -f custrpt.cbl
zowe zos-jobs submit local-file ~/zlab/labs/02-jcl-and-jes2/02-load-and-print.jcl --wait-for-output
zowe zos-jobs list jobs --owner "*" --prefix "HERC01*"
zowe zos-console issue command "D T"
```

All of these were verified against this system (mvsMF 1.4.1):

```
The user HERC01 successfully connected to z/OSMF on 'localhost'.
zos_version:        MVS 3.8j
```

**Zowe Explorer in VS Code:** mvsMF is built for Zowe CLI and Zowe Explorer
(per its documentation). Add a z/OSMF profile for `http://localhost:8080`,
user `HERC01`, and you get a tree of data sets and jobs, can edit members in
VS Code, and can submit from the editor. (The CLI commands above are verified
by this repo; the Explorer setup is up to you.)

## 4. Your automation exercise

Write a script (Bash with `zlab`/`curl`, Python, or Zowe) called
`morning-check` that an operator could run at 07:00. It should:

1. Confirm z/OSMF answers (`/zosmf/info`).
2. List every job on the spool that ended **ABEND** or **JCL ERROR** since yesterday.
3. Issue `D A,L` and `$DI` and flag any initiator that is drained.
4. Exit non-zero if anything is wrong, so it can feed an alert.

Then add it to a CI pipeline (GitHub Actions, Jenkins) that compiles the COBOL
with GnuCOBOL on every push. This repository's own `.github/workflows` is an
example.

## On real z/OS

IBM Z Xplore gives you a real z/OS with z/OSMF on HTTPS. Point a second Zowe
profile at it (see [Lab 14](../14-bridge-to-modern-zos/)) and run
the same commands. REXX on z/OS is TSO/E REXX (`EXECIO`, `OUTTRAP`, `LISTDSI`),
and z/OS also has Python, Ansible (`ibm.ibm_zos_core`) and Java for automation.

## Interview questions

- *How would you submit a job and get its RC from a pipeline?*
- *What's a Zowe team profile?*
- *Give an example of something you automated with REXX.*
