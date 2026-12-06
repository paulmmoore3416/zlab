# Lab 03 — Data sets, PDS libraries and the catalog

> **Ticket:** *"Our JCL library is out of space again (E37) and nobody knows
> which catalog our data sets are in. Add the two new members, take a backup,
> compress the library, and document where `HERC01.*` is cataloged."*

## You will learn

- Sequential (PS) vs partitioned (PO/PDS) data sets, members and directories
- `IEBUPDTE` (add members from cards), `IEBCOPY` (copy/backup/**compress**)
- TSO commands in batch with `IKJEFT01` (`LISTDS`)
- The **catalog structure**: master catalog → ALIAS → user catalog
- `IDCAMS LISTCAT`, `ALTER ... NEWNAME`, `IEHLIST LISTVTOC`
- Why a PDS "runs out of space" when it isn't full

## Do it

### 1. Add members and list the directory

```bash
zlab job labs/03-datasets-and-catalogs/01-pds-members.jcl --dd SYSTSPRT
```

`IEBUPDTE` reads `./ ADD NAME=xxx` control cards and stores everything up to
the next `./` as a member. The in-stream data uses `DD DATA,DLM=$$` because
the member itself contains `//` JCL: with plain `DD *` the first `//`
line would end the data.

`LISTDIR` runs **TSO in batch** (`PGM=IKJEFT01`, commands in `SYSTSIN`,
output in `SYSTSPRT`). Lots of real automation looks like this.

### 2. Back up and compress

```bash
zlab job labs/03-datasets-and-catalogs/02-backup-compress.jcl --dd SYSPRINT
```

A PDS never reuses the space of deleted or replaced members. Edit the same
member 50 times and the library fills up (**E37**) while holding only a
few members. `IEBCOPY` with the same data set as input and output
(*compress in place*) squeezes the dead space out. Always back up first; a
failed in-place compress can damage the library. That's why step `BACKUP` comes first.

> On z/OS, **PDSE** libraries reuse space automatically and do not need
> compressing; plain PDSs are still everywhere, though.

### 3. Who catalogs what

```bash
zlab job labs/03-datasets-and-catalogs/03-catalog.jcl --all | less
```

Find these lines in the `LISTCAT` output:

```
ALIAS --------- HERC01
     IN-CAT --- SYS1.MCAT.TK5           <- the master catalog holds the alias
     ASSOCIATIONS
       USERCAT--SYS1.UCAT.TSO           <- ...which points to this user catalog
NONVSAM ------- HERC01.ZLAB.CUSTOMER.DATA
     IN-CAT --- SYS1.UCAT.TSO
```

This is exactly how z/OS is organized: the **master catalog** holds system data
sets and **ALIAS** entries; each high-level qualifier (HLQ) is an alias that
sends lookups to a **user catalog**. Sysprogs keep user data out of the master
catalog, so a broken user catalog never takes the system down.

The `VTOC` step lists the **Volume Table of Contents** of `TSO001`: the
on-disk directory of every data set on that volume, with extents and free
space. The catalog says *which volume*; the VTOC says *where on the volume*.

## Checkpoint

- [ ] `zlab members HERC01.ZLAB.JCL` shows `BR14` and `README`
- [ ] You can draw: master catalog → alias HERC01 → SYS1.UCAT.TSO → data set → VTOC on a volume
- [ ] `HERC01.ZLAB.JCL.OLDCOPY` exists (the renamed backup)

## Break it, fix it

1. Catalog vs. VTOC: in TSO (`zlab tso`, option 6 or READY prompt) run
   `DELETE 'HERC01.ZLAB.JCL.OLDCOPY' NOSCRATCH`. The catalog entry is gone, but
   the data set is still on disk. Find it again with the `VTOC` step and
   re-catalog it with IDCAMS `DEFINE NONVSAM(NAME(...) DEVICETYPES(3390) VOLUMES(volser))`.
2. Fill a PDS: allocate a tiny PDS (`SPACE=(TRK,(1,0,2))`), add members with
   IEBUPDTE until it abends `E37`, compress it, and add again.

## On real z/OS

Same catalog model, but the catalogs are ICF catalogs (BCS + VVDS) and the
work is done with `IDCAMS` and ISPF 3.4 (DSLIST). `IEHLIST` still exists;
most people use ISPF 3.4 or `LISTCAT` instead. PDSE (`DSNTYPE=LIBRARY`) is
the modern library format.

## Interview questions

- *Difference between the catalog and the VTOC?*
- *Why does a PDS need compressing, and what's the risk?*
- *What is an alias in the master catalog for?*
