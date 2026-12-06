//HERC01G  JOB (ZLAB),'DEFINE GDG',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 07-1  Define a Generation Data Group that keeps the last 3
//* daily extracts.  Each run creates HERC01.ZLAB.DAILY.GnnnnV00;
//* when a 4th is cataloged the oldest rolls off and is SCRATCHed.
//* MVS 3.8 also needs a *model DSCB*: an uncataloged, empty data set
//* with the GDG base name on the user catalog's volume (TSO001) that
//* supplies DCB attributes. (z/OS with SMS uses a data class instead.)
//*--------------------------------------------------------------------
//* Re-runnable: a GDG base cannot be deleted while it still has
//* generations, so delete them first with a generic name (.*).
//DEFGDG   EXEC PGM=IDCAMS
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
  DELETE HERC01.ZLAB.DAILY.* NONVSAM PURGE
  DELETE HERC01.ZLAB.DAILY GDG PURGE
  SET MAXCC = 0
  DEFINE GENERATIONDATAGROUP (NAME(HERC01.ZLAB.DAILY) -
                              LIMIT(3) SCRATCH NOEMPTY)
  LISTCAT ENTRIES(HERC01.ZLAB.DAILY) ALL
/*
//*
//* Re-create the model DSCB.  SCRATCH ends RC 8 the first time
//* (nothing to scratch yet) -- read IEH... messages to confirm.
//SCRATCH  EXEC PGM=IEHPROGM
//SYSPRINT DD SYSOUT=*
//DD1      DD UNIT=3390,VOL=SER=TSO001,DISP=OLD
//SYSIN    DD *
  SCRATCH DSNAME=HERC01.ZLAB.DAILY,VOL=3390=TSO001
/*
//MODEL    EXEC PGM=IEFBR14,COND=EVEN
//DSCB     DD DSN=HERC01.ZLAB.DAILY,DISP=(NEW,KEEP),
//            UNIT=3390,VOL=SER=TSO001,SPACE=(TRK,0),
//            DCB=(RECFM=FB,LRECL=80,BLKSIZE=3120)
