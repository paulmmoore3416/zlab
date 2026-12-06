//HERC01C  JOB (ZLAB),'COMPILE CUSTRPT',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 05-2  Compile CUSTRPT from the source library and link-edit it
//* into the load library with the COBUCL catalogued procedure.
//* Override procedure DDs with procstep.ddname (COB.SYSIN, LKED...).
//*--------------------------------------------------------------------
//BUILD    EXEC COBUCL,
//             PARM.COB='LOAD,SUPMAP,SIZE=2048K,BUF=1024K,FLAGW'
//COB.SYSIN    DD DSN=HERC01.ZLAB.COBOL(CUSTRPT),DISP=SHR
//LKED.SYSLMOD DD DSN=HERC01.ZLAB.LOADLIB(CUSTRPT),DISP=SHR
