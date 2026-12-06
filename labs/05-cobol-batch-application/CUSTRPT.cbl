       IDENTIFICATION DIVISION.
       PROGRAM-ID. 'CUSTRPT'.
      *----------------------------------------------------------------
      * ZLAB LAB 05  CUSTOMER BALANCE REPORT
      * READS THE CUSTOMER MASTER (CUSTIN), PRINTS ONE LINE PER
      * CUSTOMER (RPTOUT), FLAGS BALANCES OVER THE CREDIT LIMIT AND
      * PRINTS CONTROL TOTALS.  RETURN CODE 4 IF ANY CUSTOMER IS
      * OVER LIMIT, SO THE SCHEDULER (OR COND=) CAN REACT.
      *----------------------------------------------------------------
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. IBM-370.
       OBJECT-COMPUTER. IBM-370.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT CUST-FILE   ASSIGN TO UT-S-CUSTIN.
           SELECT REPORT-FILE ASSIGN TO UT-S-RPTOUT.
       DATA DIVISION.
       FILE SECTION.
       FD  CUST-FILE
           LABEL RECORDS ARE STANDARD
           BLOCK CONTAINS 0 RECORDS
           RECORD CONTAINS 80 CHARACTERS.
       01  CUST-REC.
           05  CUST-ID           PIC X(6).
           05  CUST-NAME         PIC X(20).
           05  CUST-STATE        PIC XX.
           05  CUST-BALANCE      PIC 9(7)V99.
           05  CUST-LAST-ACT     PIC X(8).
           05  FILLER            PIC X(35).
       FD  REPORT-FILE
           LABEL RECORDS ARE OMITTED
           RECORD CONTAINS 133 CHARACTERS.
       01  REPORT-LINE           PIC X(133).
       WORKING-STORAGE SECTION.
       77  WS-EOF                PIC X     VALUE 'N'.
       77  WS-COUNT              PIC 9(5)  COMP-3 VALUE ZERO.
       77  WS-OVER-COUNT         PIC 9(5)  COMP-3 VALUE ZERO.
       77  WS-TOTAL              PIC 9(9)V99 COMP-3 VALUE ZERO.
       77  WS-LIMIT              PIC 9(7)V99 COMP-3 VALUE 100000.00.
       01  HDR-1.
           05  FILLER            PIC X     VALUE '1'.
           05  FILLER            PIC X(40) VALUE
               'ZLAB CUSTOMER BALANCE REPORT    CUSTRPT'.
       01  HDR-2.
           05  FILLER            PIC X     VALUE '0'.
           05  FILLER            PIC X(50) VALUE
               'CUST-ID  NAME                  ST       BALANCE'.
           05  FILLER            PIC X(20) VALUE '  LAST ACT  FLAG'.
       01  DETAIL-LINE.
           05  FILLER            PIC X     VALUE ' '.
           05  DL-ID             PIC X(6).
           05  FILLER            PIC XXX   VALUE SPACES.
           05  DL-NAME           PIC X(20).
           05  FILLER            PIC XX    VALUE SPACES.
           05  DL-STATE          PIC XX.
           05  FILLER            PIC XX    VALUE SPACES.
           05  DL-BALANCE        PIC Z,ZZZ,ZZ9.99.
           05  FILLER            PIC XX    VALUE SPACES.
           05  DL-LAST-ACT       PIC X(8).
           05  FILLER            PIC XX    VALUE SPACES.
           05  DL-FLAG           PIC X(10).
       01  TOTAL-LINE-1.
           05  FILLER            PIC X     VALUE '0'.
           05  FILLER            PIC X(20) VALUE 'CUSTOMERS READ:     '.
           05  TL-COUNT          PIC ZZ,ZZ9.
       01  TOTAL-LINE-2.
           05  FILLER            PIC X     VALUE ' '.
           05  FILLER            PIC X(20) VALUE 'OVER CREDIT LIMIT:  '.
           05  TL-OVER           PIC ZZ,ZZ9.
       01  TOTAL-LINE-3.
           05  FILLER            PIC X     VALUE ' '.
           05  FILLER            PIC X(20) VALUE 'TOTAL BALANCES:     '.
           05  TL-TOTAL          PIC ZZZ,ZZZ,ZZ9.99.
       PROCEDURE DIVISION.
       0000-MAIN.
           OPEN INPUT CUST-FILE OUTPUT REPORT-FILE.
           WRITE REPORT-LINE FROM HDR-1.
           WRITE REPORT-LINE FROM HDR-2.
           READ CUST-FILE AT END MOVE 'Y' TO WS-EOF.
           PERFORM 1000-PROCESS THRU 1000-EXIT UNTIL WS-EOF = 'Y'.
           MOVE WS-COUNT TO TL-COUNT.
           MOVE WS-OVER-COUNT TO TL-OVER.
           MOVE WS-TOTAL TO TL-TOTAL.
           WRITE REPORT-LINE FROM TOTAL-LINE-1.
           WRITE REPORT-LINE FROM TOTAL-LINE-2.
           WRITE REPORT-LINE FROM TOTAL-LINE-3.
           CLOSE CUST-FILE REPORT-FILE.
           IF WS-OVER-COUNT > ZERO MOVE 4 TO RETURN-CODE.
           DISPLAY 'CUSTRPT COMPLETE, RECORDS=' WS-COUNT
                   ' OVER-LIMIT=' WS-OVER-COUNT.
           STOP RUN.
       1000-PROCESS.
           ADD 1 TO WS-COUNT.
           ADD CUST-BALANCE TO WS-TOTAL.
           MOVE CUST-ID TO DL-ID.
           MOVE CUST-NAME TO DL-NAME.
           MOVE CUST-STATE TO DL-STATE.
           MOVE CUST-BALANCE TO DL-BALANCE.
           MOVE CUST-LAST-ACT TO DL-LAST-ACT.
           MOVE SPACES TO DL-FLAG.
           IF CUST-BALANCE > WS-LIMIT
               MOVE '*OVER LMT*' TO DL-FLAG
               ADD 1 TO WS-OVER-COUNT.
           WRITE REPORT-LINE FROM DETAIL-LINE.
           READ CUST-FILE AT END MOVE 'Y' TO WS-EOF.
       1000-EXIT.
           EXIT.
