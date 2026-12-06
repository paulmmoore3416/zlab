//HERC01Y  JOB (ZLAB),'S806 NOT FOUND',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 06-2  INCIDENT: "Job abends S806 right after the change."
//* S806 = the program (load module) was not found in STEPLIB/JOBLIB,
//* the link list, or LPA.  Someone dropped the STEPLIB DD.
//*--------------------------------------------------------------------
//RUN      EXEC PGM=CUSTRPT
//CUSTIN   DD DSN=HERC01.ZLAB.CUSTOMER.DATA,DISP=SHR
//RPTOUT   DD SYSOUT=*,DCB=(RECFM=FBA,LRECL=133,BLKSIZE=1330)
//SYSOUT   DD SYSOUT=*
