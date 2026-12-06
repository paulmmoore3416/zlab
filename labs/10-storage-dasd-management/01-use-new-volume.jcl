//HERC01Z  JOB (ZLAB),'USE ZLAB01',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 10-1  Put a data set on the new volume explicitly (VOL=SER),
//* then read the volume's VTOC and free space with IEHLIST.
//*--------------------------------------------------------------------
//CLEANUP  EXEC PGM=IDCAMS
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
  DELETE HERC01.ZLAB.ON.ZLAB01 NONVSAM PURGE
  SET MAXCC = 0
/*
//ALLOC    EXEC PGM=IEBGENER
//SYSPRINT DD SYSOUT=*
//SYSIN    DD DUMMY
//SYSUT1   DD DSN=HERC01.ZLAB.CUSTOMER.DATA,DISP=SHR
//SYSUT2   DD DSN=HERC01.ZLAB.ON.ZLAB01,DISP=(NEW,CATLG,DELETE),
//            UNIT=3390,VOL=SER=ZLAB01,SPACE=(CYL,(1,1)),
//            DCB=(RECFM=FB,LRECL=80,BLKSIZE=3120)
//VTOC     EXEC PGM=IEHLIST
//SYSPRINT DD SYSOUT=*
//DD1      DD UNIT=3390,VOL=SER=ZLAB01,DISP=OLD
//SYSIN    DD *
  LISTVTOC FORMAT,VOL=3390=ZLAB01
/*
