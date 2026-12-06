//HERC01X  JOB (ZLAB),'S0C7 BAD DATA',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 06-1  INCIDENT: "Nightly CUSTRPT abended S0C7."
//* Step MKDATA builds tonight's feed from an upstream system -- one
//* record has a balance keyed as text.  Step RUN abends S0C7 (data
//* exception: packed-decimal arithmetic on non-numeric data).
//* Your task: find the bad record, fix the feed, rerun.
//*--------------------------------------------------------------------
//MKDATA   EXEC PGM=IEBGENER
//SYSPRINT DD SYSOUT=*
//SYSIN    DD DUMMY
//SYSUT2   DD DSN=&&FEED,DISP=(NEW,PASS),UNIT=SYSDA,
//            SPACE=(TRK,(1,1)),DCB=(RECFM=FB,LRECL=80,BLKSIZE=3120)
//SYSUT1   DD *
200001IRON HORSE RAIL     TX00012500020261201
200002JUNIPER CLINICS     NM00007310020261202
200003KESTREL AVIATION    TX0012,500.20261203
200004LONE STAR BAKERY    TX00000845020261203
/*
//RUN      EXEC PGM=CUSTRPT
//STEPLIB  DD DSN=HERC01.ZLAB.LOADLIB,DISP=SHR
//CUSTIN   DD DSN=&&FEED,DISP=(OLD,DELETE)
//RPTOUT   DD SYSOUT=*,DCB=(RECFM=FBA,LRECL=133,BLKSIZE=1330)
//SYSOUT   DD SYSOUT=*
//SYSUDUMP DD SYSOUT=*
