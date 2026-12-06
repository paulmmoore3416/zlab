//HERC01V  JOB (ZLAB),'VSAM KSDS',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 04-1  Define a VSAM KSDS keyed on CUST-ID (cols 1-6), load it
//* from the sequential customer file with REPRO, and print it.
//* Requires lab 02 (HERC01.ZLAB.CUSTOMER.DATA).
//* UNIQUE: MVS 3.8 VSAM sub-allocates from VSAM data space owned by
//* a catalog; UNIQUE gives the cluster its own extents instead.
//* (On z/OS every cluster behaves like UNIQUE -- the option is gone.)
//*--------------------------------------------------------------------
//DEFINE   EXEC PGM=IDCAMS
//SYSPRINT DD SYSOUT=*
//SYSIN    DD *
  DELETE HERC01.ZLAB.CUSTOMER.KSDS CLUSTER PURGE
  SET MAXCC = 0
  DEFINE CLUSTER (NAME(HERC01.ZLAB.CUSTOMER.KSDS)  -
                  INDEXED                          -
                  UNIQUE                           -
                  KEYS(6 0)                        -
                  RECORDSIZE(80 80)                -
                  TRACKS(5 5)                      -
                  VOLUMES(TSO001)                  -
                  FREESPACE(10 10)                 -
                  SHAREOPTIONS(2 3))               -
         DATA   (NAME(HERC01.ZLAB.CUSTOMER.KSDS.DATA)  -
                  CONTROLINTERVALSIZE(4096))       -
         INDEX  (NAME(HERC01.ZLAB.CUSTOMER.KSDS.INDEX))
/*
//LOAD     EXEC PGM=IDCAMS,COND=(0,NE)
//SYSPRINT DD SYSOUT=*
//IN       DD DSN=HERC01.ZLAB.CUSTOMER.DATA,DISP=SHR
//SYSIN    DD *
  REPRO INFILE(IN) OUTDATASET(HERC01.ZLAB.CUSTOMER.KSDS)
  PRINT INDATASET(HERC01.ZLAB.CUSTOMER.KSDS) CHARACTER COUNT(3)
  PRINT INDATASET(HERC01.ZLAB.CUSTOMER.KSDS) CHARACTER -
        FROMKEY(100005) TOKEY(100005)
  LISTCAT ENTRIES(HERC01.ZLAB.CUSTOMER.KSDS) ALL
/*
