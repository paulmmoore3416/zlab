//HERC01A  JOB (ZLAB),'ALLOCATE DATASETS',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 02-1  Allocate a sequential data set and a PDS with IEFBR14.
//* Step CLEANUP makes the job re-runnable: IDCAMS deletes the data
//* sets if they exist, and SET MAXCC=0 hides "not found" (RC 8).
//*--------------------------------------------------------------------
//CLEANUP  EXEC PGM=IDCAMS
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
  DELETE HERC01.ZLAB.CUSTOMER.DATA NONVSAM PURGE
  DELETE HERC01.ZLAB.JCL           NONVSAM PURGE
  SET MAXCC = 0
/*
//ALLOC    EXEC PGM=IEFBR14
//CUSTDATA DD DSN=HERC01.ZLAB.CUSTOMER.DATA,DISP=(NEW,CATLG,DELETE),
//            UNIT=SYSDA,SPACE=(TRK,(5,5),RLSE),
//            DCB=(DSORG=PS,RECFM=FB,LRECL=80,BLKSIZE=3120)
//JCLLIB   DD DSN=HERC01.ZLAB.JCL,DISP=(NEW,CATLG,DELETE),
//            UNIT=SYSDA,SPACE=(TRK,(10,5,10)),
//            DCB=(DSORG=PO,RECFM=FB,LRECL=80,BLKSIZE=3120)
