//HERC01J  JOB (ZLAB),'JCL ERROR',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 06-3  INCIDENT: "Job never ran -- JCL ERROR."
//* The input data set name has a typo.  Nothing executes: the
//* initiator fails allocation (IEF212I DATA SET NOT FOUND).
//*--------------------------------------------------------------------
//RUN      EXEC PGM=CUSTRPT
//STEPLIB  DD DSN=HERC01.ZLAB.LOADLIB,DISP=SHR
//CUSTIN   DD DSN=HERC01.ZLAB.CUSTOMR.DATA,DISP=SHR
//RPTOUT   DD SYSOUT=*,DCB=(RECFM=FBA,LRECL=133,BLKSIZE=1330)
//SYSOUT   DD SYSOUT=*
