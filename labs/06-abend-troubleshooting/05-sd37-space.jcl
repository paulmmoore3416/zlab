//HERC01D  JOB (ZLAB),'SD37 NO SPACE',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 06-5  INCIDENT: "Extract job abends SD37."
//* D37 = primary space full and NO secondary was coded.
//* (B37 = no more extents / volume full, E37 = no more volumes or
//* PDS directory/extents exhausted.)  IEBDG generates 20000 records
//* into a 1-track data set.
//*--------------------------------------------------------------------
//GEN      EXEC PGM=IEBDG
//SYSPRINT DD SYSOUT=*
//OUT      DD DSN=&&EXTRACT,DISP=(NEW,DELETE),UNIT=SYSDA,
//            SPACE=(TRK,1),DCB=(RECFM=FB,LRECL=80,BLKSIZE=800)
//SYSIN    DD *
  DSD OUTPUT=(OUT)
  FD  NAME=F1,LENGTH=80,FORMAT=AN,ACTION=RP
  CREATE QUANTITY=20000,NAME=F1
  END
/*
