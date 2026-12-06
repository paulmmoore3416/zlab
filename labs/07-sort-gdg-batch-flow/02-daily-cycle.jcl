//HERC01N  JOB (ZLAB),'DAILY CYCLE',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 07-2  Nightly cycle: SORT -> new generation (+1) -> report.
//* Sort key: STATE ascending, then BALANCE descending.
//* Run this 4 times, then LISTCAT: only 3 generations remain.
//*--------------------------------------------------------------------
//SORT     EXEC PGM=IERRCO00
//SORTLIB  DD DSN=SYS1.SORTLIB,DISP=SHR
//SYSOUT   DD SYSOUT=*
//SORTIN   DD DSN=HERC01.ZLAB.CUSTOMER.DATA,DISP=SHR
//SORTOUT  DD DSN=HERC01.ZLAB.DAILY(+1),DISP=(NEW,CATLG,DELETE),
//            UNIT=SYSDA,SPACE=(TRK,(5,5),RLSE),
//            DCB=(RECFM=FB,LRECL=80,BLKSIZE=3120)
//SORTWK01 DD UNIT=SYSDA,SPACE=(CYL,1)
//SORTWK02 DD UNIT=SYSDA,SPACE=(CYL,1)
//SORTWK03 DD UNIT=SYSDA,SPACE=(CYL,1)
//SYSIN    DD *
  SORT FIELDS=(27,2,CH,A,29,9,ZD,D)
/*
//REPORT   EXEC PGM=CUSTRPT,COND=(0,NE,SORT)
//STEPLIB  DD DSN=HERC01.ZLAB.LOADLIB,DISP=SHR
//CUSTIN   DD DSN=HERC01.ZLAB.DAILY(+1),DISP=SHR
//RPTOUT   DD SYSOUT=*,DCB=(RECFM=FBA,LRECL=133,BLKSIZE=1330)
//SYSOUT   DD SYSOUT=*
