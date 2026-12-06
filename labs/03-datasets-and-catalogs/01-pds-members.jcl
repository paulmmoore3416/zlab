//HERC01P  JOB (ZLAB),'PDS MEMBERS',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 03-1  Add members to a PDS with IEBUPDTE, then list the
//* directory with IEHLIST.  Requires lab 02 (HERC01.ZLAB.JCL).
//*--------------------------------------------------------------------
//ADDMEM   EXEC PGM=IEBUPDTE,PARM=NEW
//SYSPRINT DD SYSOUT=*
//SYSUT2   DD DSN=HERC01.ZLAB.JCL,DISP=OLD
//SYSIN    DD DATA,DLM=$$
./ ADD NAME=README
THIS LIBRARY HOLDS THE ZLAB PRACTICE JOBS.
./ ADD NAME=BR14
//HERC01Z  JOB (ZLAB),'BR14',CLASS=A,MSGCLASS=X
//STEP1    EXEC PGM=IEFBR14
./ ENDUP
$$
//* List the directory with TSO in batch (IKJEFT01) -- works no
//* matter which volume the data set landed on.
//LISTDIR  EXEC PGM=IKJEFT01
//SYSTSPRT DD SYSOUT=*
//SYSTSIN  DD *
  LISTDS 'HERC01.ZLAB.JCL' MEMBERS STATUS
  LISTDS 'HERC01.ZLAB.CUSTOMER.DATA'
/*
