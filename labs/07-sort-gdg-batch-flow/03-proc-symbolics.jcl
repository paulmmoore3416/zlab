//HERC01Q  JOB (ZLAB),'PROC SYMBOLICS',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 07-3  Production JCL is built from PROCs with symbolic
//* parameters so one procedure serves every environment.  The same
//* PROC runs against today's generation (0) and yesterday's (-1).
//*--------------------------------------------------------------------
//CUSTRUN  PROC GEN='0',HLQ='HERC01.ZLAB'
//RUN      EXEC PGM=CUSTRPT
//STEPLIB  DD DSN=&HLQ..LOADLIB,DISP=SHR
//CUSTIN   DD DSN=&HLQ..DAILY(&GEN),DISP=SHR
//RPTOUT   DD SYSOUT=*,DCB=(RECFM=FBA,LRECL=133,BLKSIZE=1330)
//SYSOUT   DD SYSOUT=*
//         PEND
//*
//TODAY    EXEC CUSTRUN
//YESTRDAY EXEC CUSTRUN,GEN='-1'
//LISTGDG  EXEC PGM=IDCAMS
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
  LISTCAT LEVEL(HERC01.ZLAB.DAILY) NAME
/*
