//HERC03V  JOB (ZLAB),'TRY TO UPDATE',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1)
//*--------------------------------------------------------------------
//* LAB 09-2  Submit this as HERC03 (a regular user):
//*    ZOSMF_USER=HERC03 ZOSMF_PASS=PASS4U zosmf job 02-viol...jcl
//* READ succeeds (UACC READ); the UPDATE step abends S913 --
//* "not authorized", RAKF's ICH408I explains who/what/why.
//*--------------------------------------------------------------------
//READ     EXEC PGM=IEBGENER
//SYSPRINT DD SYSOUT=*
//SYSIN    DD DUMMY
//SYSUT1   DD DSN=HERC01.ZLAB.CUSTOMER.DATA,DISP=SHR
//SYSUT2   DD SYSOUT=*
//UPDATE   EXEC PGM=IEBGENER
//SYSPRINT DD SYSOUT=*
//SYSIN    DD DUMMY
//SYSUT1   DD *
999999HACKED RECORD       XX00000000120261206
/*
//SYSUT2   DD DSN=HERC01.ZLAB.CUSTOMER.DATA,DISP=MOD
