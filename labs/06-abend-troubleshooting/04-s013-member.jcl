//HERC01M  JOB (ZLAB),'S013 OPEN ERR',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 06-4  INCIDENT: "Copy step abends S013-18."
//* S013 = OPEN failed.  Reason 18 = the PDS member does not exist.
//* Allocation succeeds (the library is there) -- OPEN fails.
//*--------------------------------------------------------------------
//COPY     EXEC PGM=IEBGENER
//SYSPRINT DD SYSOUT=*
//SYSIN    DD DUMMY
//SYSUT1   DD DSN=HERC01.ZLAB.JCL(NOSUCH),DISP=SHR
//SYSUT2   DD SYSOUT=*
