//READTEST JOB (ZLAB),'READ TEST',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1)
//*--------------------------------------------------------------------
//* LAB 09-5  Submit as AUDITR1 (expect RC 0) and as HERC03 (expect
//* S913) after 03-protect-and-grant.jcl:
//*   ZOSMF_USER=AUDITR1 ZOSMF_PASS=AUDIT26 zosmf job 05-read...jcl
//*   ZOSMF_USER=HERC03  ZOSMF_PASS=PASS4U  zosmf job 05-read...jcl
//*--------------------------------------------------------------------
//READ     EXEC PGM=IEBGENER
//SYSPRINT DD SYSOUT=*
//SYSIN    DD DUMMY
//SYSUT1   DD DSN=HERC01.ZLAB.CUSTOMER.DATA,DISP=SHR
//SYSUT2   DD SYSOUT=*
