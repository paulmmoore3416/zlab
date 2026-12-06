//HERC01R  JOB (ZLAB),'RUN CUSTRPT',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 05-3  Run the program from the load library.  Expect RC 4:
//* one customer is over the credit limit, and the program says so
//* through RETURN-CODE.  Step NOTIFY only runs when RUN ends RC>=4.
//*--------------------------------------------------------------------
//RUN      EXEC PGM=CUSTRPT
//STEPLIB  DD DSN=HERC01.ZLAB.LOADLIB,DISP=SHR
//CUSTIN   DD DSN=HERC01.ZLAB.CUSTOMER.DATA,DISP=SHR
//RPTOUT   DD SYSOUT=*,DCB=(RECFM=FBA,LRECL=133,BLKSIZE=1330)
//SYSOUT   DD SYSOUT=*
//*
//NOTIFY   EXEC PGM=IEBGENER,COND=(4,GT,RUN)
//SYSPRINT DD SYSOUT=*
//SYSIN    DD DUMMY
//SYSUT2   DD SYSOUT=*
//SYSUT1   DD *
CUSTRPT FOUND CUSTOMERS OVER THEIR CREDIT LIMIT -- ROUTE TO CREDIT DEPT
/*
