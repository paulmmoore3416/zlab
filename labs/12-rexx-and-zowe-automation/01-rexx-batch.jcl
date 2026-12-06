//HERC01X  JOB (ZLAB),'REXX IN BATCH',CLASS=A,MSGCLASS=X,
//             MSGLEVEL=(1,1),NOTIFY=HERC01
//*--------------------------------------------------------------------
//* LAB 12-1  Run a REXX exec in batch (BREXX/370, REXX-compatible).
//* REXX is the automation language of z/OS: operators and sysprogs
//* use it for health checks, report scraping and housekeeping.
//* This exec reads the customer file and summarises balances by state.
//*--------------------------------------------------------------------
//REXX     EXEC PGM=BREXX,PARM='RXRUN',REGION=8192K
//STEPLIB  DD DSN=BREXX.LINKLIB,DISP=SHR
//RXLIB    DD DSN=BREXX.RXLIB,DISP=SHR
//STDIN    DD DUMMY
//STDOUT   DD SYSOUT=*,DCB=(RECFM=FB,LRECL=140,BLKSIZE=5600)
//STDERR   DD SYSOUT=*,DCB=(RECFM=FB,LRECL=140,BLKSIZE=5600)
//CUSTIN   DD DSN=HERC01.ZLAB.CUSTOMER.DATA,DISP=SHR
//* DD DATA,DLM=@@ -- a plain DD * would end at the first line that
//* starts with /* ... which is how every REXX exec begins!
//RXRUN    DD DATA,DLM=@@
/* REXX - balance summary by state                                  */
"EXECIO * DISKR CUSTIN (STEM rec. FINIS"
if rc <> 0 then do; say 'EXECIO failed rc='rc; exit 8; end
total. = 0; count. = 0; states = ''
do i = 1 to rec.0
  st  = substr(rec.i, 27, 2)
  bal = substr(rec.i, 29, 9) / 100
  if wordpos(st, states) = 0 then states = states st
  total.st = total.st + bal
  count.st = count.st + 1
end
say 'STATE  CUSTOMERS        BALANCE'
do w = 1 to words(states)
  st = word(states, w)
  say left(st,6) right(count.st,9) right(format(total.st,,2),14)
end
say rec.0 'records read on' date() time()
exit 0
@@
