# Lab 10 — Storage: add a DASD volume to a running system

> **Change request CHG0063:** *"Application team needs a dedicated 3390 for
> their data. Install it at device address 193 as volume `ZLAB01`, make it a
> storage volume, prove a data set can be allocated on it, and make sure it
> comes back after the next IPL."*

Adding a disk end to end is a real systems-programmer task. It touches the
hardware configuration, the operator console, the VTOC, PARMLIB and the IPL.

## You will learn

- Device addresses (CUU), UCBs, and why the address must exist in the I/O config
- Volume label and VTOC; mount and use attributes: **STORAGE / PUBLIC / PRIVATE**, **RESIDENT**
- Operator commands: `D U`, `V cuu,ONLINE|OFFLINE`, `M cuu,VOL=(SL,volser),USE=...`
- `SYS1.PARMLIB(VATLSTxx)`: volume attributes applied at IPL
- Proving a change survives an IPL

## Do it

### 1. Survey the storage

```bash
zlab oper 'D U,DASD,ONLINE'
```

```
UNIT TYPE STATUS  VOLSER VOLSTATE   UNIT TYPE STATUS  VOLSER VOLSTATE
190  3390 O       TSO001 STRG/RSDNT 191  3390 O       TSO002 STRG/RSDNT
290  3390 A       WORK01  PUB/RSDNT 390  3390 S       TK5RES PRIV/RSDNT
```

`STRG` volumes take non-specific permanent allocations (`UNIT=SYSDA` without
`VOL=SER`), `PUB` takes temporary ones, `PRIV` only gets data sets that ask for
the volume by name. `S` = system residence (the IPL volume).

```bash
zlab oper 'D U,DASD,OFFLINE'
```

The 3390 addresses `193`-`196` exist in the I/O configuration (MVS has UCBs for
them) but have no disk behind them. You'll install one at 193.

### 2. "Install the hardware"

The emulator stands in for the hardware team. Inside the VM:

```bash
zlab ssh
zlab-newvol ZLAB01 193
```

It builds an empty 3390 image with a volume label and a 15-track VTOC
(Hercules `dasdload`), attaches it at 193, and records it in `conf/local.cnf`
so it's attached at every IPL. Read the script: it's short.

### 3. Bring it online (you are the operator now)

```bash
zlab oper 'V 193,ONLINE'                         # IEE302I 193 ONLINE
zlab oper 'M 193,VOL=(SL,ZLAB01),USE=STORAGE'
zlab oper 'D U,DASD,ONLINE'                      # 193 3390 O ZLAB01 STRG/RSDNT
```

### 4. Use it

```bash
zlab job labs/10-storage-dasd-management/01-use-new-volume.jcl --dd SYSPRINT
```

On the first allocation you'll see:

```
IEC604I VTOC CONVERT ROUTINE ENTERED ON 193,ZLAB01,DOS
```

The new VTOC has no free-space map yet (it's flagged DOS format), so MVS
builds it on first use. Then `IEHLIST LISTVTOC` shows the VTOC, your data set
and the free extents.

### 5. Make it permanent and prove it

`USE=STORAGE` from the `M` command lasts only until the next IPL. Add the
volume to the Volume Attribute List: edit `SYS1.PARMLIB(VATLST00)` in ISPF
(`zlab tso`, then option 2) or from the command line:

```bash
zlab cat 'SYS1.PARMLIB(VATLST00)' > /tmp/vat
printf '%-38s%s\n' 'ZLAB* ,0,0,3390    ,N' 'zlab lab volumes' >> /tmp/vat
zlab put /tmp/vat 'SYS1.PARMLIB(VATLST00)'
```

The fields are `volser, mount-attr (0=resident), use-attr (0=storage
1=public 2=private), device type, mount-message`. Then **prove it**:

```bash
zlab shutdown && zlab ipl
zlab oper 'D U,DASD,ONLINE'      # 193 ... ZLAB01 STRG/RSDNT, with nobody typing M
```

> **Change hygiene:** you edited PARMLIB. Keep a copy of the member before
> you change it, and IPL in a planned window. A PARMLIB typo can stop the
> next IPL. On z/OS you would also check the syntax first (for example with
> `SETPROG`/`SET` commands or a test LPAR).

## Field notes (what didn't work, and why)

These came up while building the lab. They're a good taste of real sysprog work:

| Tried | Result | Why |
|---|---|---|
| Hercules `dasdinit` volume | `IEC603I VTOC ERRORS MAY EXIST` and every allocation JCL-errored | the VTOC it writes isn't usable by MVS 3.8 DADSM; `dasdload` writes a proper one |
| `ICKDSF INIT` on the 3390 | `ICK30712I DEVICE TYPE VERIFICATION FAILED` | the ICKDSF on MVS 3.8 is release 6.0, which predates the 3390 |
| `ICKDSF INIT` on a 3380 (`dasdinit` without `-a`) | `ICK21000I ALTERNATE TRACK ... UNRECOVERABLE` | no alternate cylinders; `dasdinit -a` adds them |
| ICKDSF on a 3380 with alternates | WTOR `ICK003D REPLY U TO ALTER VOLUME 180 CONTENTS, ELSE T` | the operator must confirm destroying a volume. Good. |

## Checkpoint

- [ ] `ZLAB01` is `STRG/RSDNT` after an IPL without manual commands
- [ ] `HERC01.ZLAB.ON.ZLAB01` exists on ZLAB01
- [ ] You can explain STORAGE vs PUBLIC vs PRIVATE

## Break it, fix it

1. `V 193,OFFLINE` while a job has a data set on it open (run lab 06's looping
   job against a data set on ZLAB01). What does MVS say, and when does the
   device actually go offline?
2. Mount it `USE=PRIVATE` and rerun the allocation without `VOL=SER`. Where
   does the data set go?

## On real z/OS

The I/O configuration comes from HCD (IODF) and devices are added
dynamically with `ACTIVATE`; volumes are initialized with ICKDSF; DFSMS puts
volumes in **storage groups** and ACS routines decide placement, so `USE=`
attributes matter much less. `D U`, `V ONLINE/OFFLINE` and the VTOC are the
same, and `DS QD`/`D M=DEV` add path information.

## Interview questions

- *Walk me through adding a new DASD volume.*
- *A volume shows `PENDING OFFLINE`. What does that mean?*
- *What's a VTOC and what's in it?*
