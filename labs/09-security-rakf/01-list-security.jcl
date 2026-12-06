//HERC01U  JOB (ZLAB),'LIST SECURITY',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 09-1  Who exists and what protects what.  Run as HERC01 (it
//* has SPECIAL).  RACF equivalents:  LISTUSER -> LISTUSER,
//* LISTP -> RLIST / LISTDSD.
//*--------------------------------------------------------------------
//TSO      EXEC PGM=IKJEFT01
//SYSTSPRT DD SYSOUT=*
//SYSTSIN  DD *
  LISTUSER HERC
  LISTUSER IBMUSER
  LISTP *
/*
