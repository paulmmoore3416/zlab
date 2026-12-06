//HERC01CL JOB (ZLAB),'COMPILE CLIST',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 06-6  Recompile CUSTRPT with CLIST (condensed listing: the
//* offset of every verb) and DMAP (data map), so a dump's PSW can be
//* turned into a COBOL statement.  Same program, richer listing.
//*--------------------------------------------------------------------
//BUILD    EXEC COBUCL,
//             PARM.COB='LOAD,CLIST,DMAP,SIZE=2048K,BUF=1024K'
//COB.SYSIN    DD DSN=HERC01.ZLAB.COBOL(CUSTRPT),DISP=SHR
//LKED.SYSLMOD DD DSN=HERC01.ZLAB.LOADLIB(CUSTRPT),DISP=SHR
