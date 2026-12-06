//HERC01G  JOB (ZLAB),'PROTECT ZLAB',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 09-3  Security admin request:  "Lock HERC01.ZLAB.* down.  Only
//* ADMIN may change it; the new auditor AUDITR1 may read it; nobody
//* else may see it."  Then refresh RAKF's in-core tables.
//* RACF equivalents:  ADDUSER, ADDSD 'HERC01.ZLAB.*' UACC(NONE),
//* PERMIT ... ACCESS(READ),  SETROPTS RACLIST REFRESH.
//* To re-run this job, run 04-undo.jcl first.
//*--------------------------------------------------------------------
//ADMIN    EXEC PGM=IKJEFT01
//SYSTSPRT DD SYSOUT=*
//SYSTSIN  DD *
  ADDUSER AUDITR1 PASSWORD(AUDIT26) DFLTGRP(AUDITORS)
  ADDSD HERC01.ZLAB.* UACC(NONE)
  PERMIT HERC01.ZLAB.* CLASS(DATASET) ID(ADMIN) ACCESS(ALTER)
  PERMIT HERC01.ZLAB.* CLASS(DATASET) ID(AUDITORS) ACCESS(READ)
/*
//* Load the changed USERS and PROFILES members into storage
//RAKFUSER EXEC RAKFUSER
//RAKFPROF EXEC RAKFPROF
//* Verify from the in-core tables (what RAKF actually enforces now)
//VERIFY   EXEC PGM=IKJEFT01
//SYSTSPRT DD SYSOUT=*
//SYSTSIN  DD *
  LISTUSER AUDITR1
  LISTP HERC01.ZLAB
/*
