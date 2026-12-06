//HERC01K  JOB (ZLAB),'IEBCOPY BACKUP',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 03-2  Back up a PDS with IEBCOPY, then compress it in place.
//* A PDS never re-uses space freed by deleted/replaced members until
//* it is compressed -- the classic cause of E37 abends.
//*--------------------------------------------------------------------
//CLEANUP  EXEC PGM=IDCAMS
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
  DELETE HERC01.ZLAB.JCL.BACKUP NONVSAM PURGE
  SET MAXCC = 0
/*
//BACKUP   EXEC PGM=IEBCOPY
//SYSPRINT DD SYSOUT=*
//IN       DD DSN=HERC01.ZLAB.JCL,DISP=SHR
//OUT      DD DSN=HERC01.ZLAB.JCL.BACKUP,DISP=(NEW,CATLG,DELETE),
//            UNIT=SYSDA,SPACE=(TRK,(10,5,10)),
//            DCB=(DSORG=PO,RECFM=FB,LRECL=80,BLKSIZE=3120)
//SYSUT3   DD UNIT=SYSDA,SPACE=(TRK,(5,5))
//SYSIN    DD *
  COPY OUTDD=OUT,INDD=IN
/*
//COMPRESS EXEC PGM=IEBCOPY
//SYSPRINT DD SYSOUT=*
//PDS      DD DSN=HERC01.ZLAB.JCL,DISP=OLD
//SYSUT3   DD UNIT=SYSDA,SPACE=(TRK,(5,5))
//SYSIN    DD *
  COPY OUTDD=PDS,INDD=PDS
/*
