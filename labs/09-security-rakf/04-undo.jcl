//HERC01H  JOB (ZLAB),'UNDO LAB 09',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 09-4  Back out the change (every change needs a back-out plan).
//*--------------------------------------------------------------------
//ADMIN    EXEC PGM=IKJEFT01
//SYSTSPRT DD SYSOUT=*
//SYSTSIN  DD *
  RDELETE HERC01.ZLAB.* CLASS(DATASET)
  DELUSER AUDITR1
  LISTP HERC01.ZLAB
/*
//RAKFUSER EXEC RAKFUSER
//RAKFPROF EXEC RAKFPROF
