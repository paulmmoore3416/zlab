//HERC01L  JOB (ZLAB),'CATALOG WORK',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 03-3  Look at the catalog: which catalog owns HERC01.*, what
//* the entries say, and rename a data set with IDCAMS ALTER.
//*--------------------------------------------------------------------
//LISTCAT  EXEC PGM=IDCAMS
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
  LISTCAT LEVEL(HERC01.ZLAB) ALL
  LISTCAT ENTRIES(HERC01) ALIAS ALL
/*
//RENAME   EXEC PGM=IDCAMS
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
  DELETE HERC01.ZLAB.JCL.OLDCOPY NONVSAM PURGE
  SET MAXCC = 0
  ALTER HERC01.ZLAB.JCL.BACKUP NEWNAME(HERC01.ZLAB.JCL.OLDCOPY)
  LISTCAT LEVEL(HERC01.ZLAB.JCL) NAME
/*
//* IEHLIST needs to be told the volume: VOL=device=volser.
//VTOC     EXEC PGM=IEHLIST
//SYSPRINT DD SYSOUT=*
//DD1      DD UNIT=3390,VOL=SER=TSO001,DISP=OLD
//SYSIN    DD *
  LISTVTOC VOL=3390=TSO001
/*
