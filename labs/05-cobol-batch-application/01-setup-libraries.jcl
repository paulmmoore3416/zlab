//HERC01S  JOB (ZLAB),'COBOL LIBRARIES',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 05-1  Source library (FB 80) and load library (RECFM=U) --
//* the two libraries every application team owns.
//*--------------------------------------------------------------------
//CLEANUP  EXEC PGM=IDCAMS
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
  DELETE HERC01.ZLAB.COBOL   NONVSAM PURGE
  DELETE HERC01.ZLAB.LOADLIB NONVSAM PURGE
  SET MAXCC = 0
/*
//ALLOC    EXEC PGM=IEFBR14
//SRC      DD DSN=HERC01.ZLAB.COBOL,DISP=(NEW,CATLG,DELETE),
//            UNIT=SYSDA,SPACE=(TRK,(15,5,10)),
//            DCB=(DSORG=PO,RECFM=FB,LRECL=80,BLKSIZE=3120)
//LOAD     DD DSN=HERC01.ZLAB.LOADLIB,DISP=(NEW,CATLG,DELETE),
//            UNIT=SYSDA,SPACE=(TRK,(15,5,10)),
//            DCB=(DSORG=PO,RECFM=U,BLKSIZE=19069)
