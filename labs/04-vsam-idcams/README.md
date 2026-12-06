# Lab 04 — VSAM with IDCAMS

> **Ticket:** *"The customer-service app needs keyed lookups by customer ID.
> Build a KSDS from the customer extract, prove a direct read by key works,
> and give us a backup/restore procedure."*

VSAM is how online systems (CICS, IMS, batch) store keyed data on z/OS. You
create and look after it with one utility: **IDCAMS**.

## You will learn

- KSDS anatomy: cluster, data component, index component, key, CI/CA, free space
- `DEFINE CLUSTER`, `REPRO`, `PRINT` (full and by key), `LISTCAT ALL`
- `EXPORT` / `IMPORT`: the standard backup, reorganisation and migration pattern
- `SHAREOPTIONS`, and why VSAM is "re-runnable" only if you delete first

## Do it

```bash
zlab job labs/04-vsam-idcams/01-define-load-ksds.jcl --dd SYSPRINT | less
```

What to look for in `SYSPRINT`:

- `DEFINE CLUSTER` → `IDC0001I FUNCTION COMPLETED, HIGHEST CONDITION CODE WAS 0`
- `REPRO` → `IDC0005I NUMBER OF RECORDS PROCESSED WAS 8`
- `PRINT ... FROMKEY(100005) TOKEY(100005)` → **one** record: a direct keyed read
- `LISTCAT ... ALL` → `KEYLEN 6, RKP 0`, `CISIZE 4096`, `FREESPACE-%CI 10`,
  `REC-TOTAL 8`, the volume, and the extents

Then back it up and restore it:

```bash
zlab job labs/04-vsam-idcams/02-export-import.jcl --dd SYSPRINT
```

`EXPORT ... TEMPORARY` writes a *portable* copy and keeps the cluster.
`IMPORT` deletes and redefines the cluster from the portable copy and reloads
it. The same two commands do backups, reorgs (squeezing out CI/CA splits) and
moves to another system.

### Field note: two MVS 3.8 traps (kept deliberately)

1. **`UNIQUE`.** Without it, MVS 3.8 VSAM tries to *sub-allocate* from VSAM data
   space owned by the catalog and fails with
   `IDC3025I INSUFFICIENT SUBALLOCATION DATA SPACE`. `UNIQUE` gives the cluster
   its own extents. (z/OS removed sub-allocation; every cluster behaves this way.)
2. **The portable data set needs a `BLKSIZE`.** Without one, `IMPORT` fails with
   `IDC3606I PORTABILITY DATA SET IN ERROR` even though `EXPORT` said
   `IDC0594I PORTABLE DATA SET CREATED SUCCESSFULLY`. Lesson: a successful
   backup proves nothing. **Test the restore.**

## Checkpoint

- [ ] `PRINT FROMKEY(100005)` returns EAGLE CREDIT UNION
- [ ] `LISTCAT` shows `HERC01.ZLAB.CUSTOMER.KSDS` with `.DATA` and `.INDEX` components
- [ ] You can explain a CI split and what `FREESPACE(10 10)` buys you

## Break it, fix it

1. `REPRO` the sequential file into the KSDS a second time:

   ```
   IDC3302I  ACTION ERROR ON HERC01.ZLAB.CUSTOMER.KSDS
   IDC3308I ** DUPLICATE RECORD X'F1F0F0F0F0'
   IDC3003I FUNCTION TERMINATED. CONDITION CODE IS 12
   ```

   `X'F1F0F0F0F0'` is EBCDIC for `10000`, the start of key `100001`. Learn
   to read hex in messages. Re-run with `REPLACE` on the `REPRO` statement and
   compare.
2. Sort order matters: create a sequential file with keys out of order and
   `REPRO` it into an empty KSDS. Read the error, then sort it first (lab 07).

## On real z/OS

Same IDCAMS commands. Additions you'll meet: `DEFINE CLUSTER ... DATACLAS`
(SMS), extended-format/extended-addressability KSDS (>4 GB), VSAM RLS for
sharing across a sysplex, and `VERIFY` after an abnormal close. CICS files are
usually KSDSs defined exactly like this one.

## Interview questions

- *KSDS vs ESDS vs RRDS?*
- *What happens on a CI split? A CA split?*
- *How would you back up and reorganise a busy KSDS?*
