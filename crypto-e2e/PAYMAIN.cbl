       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAYMAIN.
      * Payments driver: routes one transaction to a crypto service,
      * then runs the nightly batch steps. No findings of its own.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY ICSFPARM.
       01  WS-TXN-TYPE      PIC X.
       01  WS-CARD-TYPE     PIC X     VALUE 'V'.
       01  WS-PGM           PIC X(8).
       01  PM-IV            PIC X(16).
       01  PM-TEXT          PIC X(64).
       01  PM-CIPHER        PIC X(64).
       PROCEDURE DIVISION.
       0000-MAIN SECTION.
       0000-START.
           PERFORM 1000-START THRU 1000-EXIT.
           PERFORM 2000-START.
           PERFORM 3000-START.
           STOP RUN.
       1000-INIT SECTION.
       1000-START.
           ACCEPT WS-TXN-TYPE.
           ACCEPT PM-TEXT.
           IF WS-TXN-TYPE = SPACE
              GO TO 1000-EXIT
           END-IF.
           CALL 'CSNBRNGL' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RNG-COUNT RNG-RULE RES-LEN RESERVED
                RND-LEN PM-IV.
           IF ICSF-RC NOT = 0 PERFORM 9000-FAIL END-IF.
       1000-EXIT.
           EXIT.
       2000-ROUTE SECTION.
       2000-START.
           EVALUATE WS-TXN-TYPE
              WHEN 'E'
                 MOVE 'PAYENCR' TO WS-PGM
                 CALL WS-PGM USING PM-TEXT PM-CIPHER
              WHEN 'D'
                 MOVE 'PAYDECR' TO WS-PGM
                 CALL WS-PGM USING PM-IV PM-CIPHER PM-TEXT
              WHEN 'C'
                 CALL 'CARDTOK' USING WS-CARD-TYPE
              WHEN 'H'
                 CALL 'HASHPIN'
              WHEN 'T'
                 CALL 'TOKVAULT'
              WHEN OTHER
                 CALL 'LEGACYDES'
           END-EVALUATE.
       3000-BATCH SECTION.
       3000-START.
           CALL 'BATCHKEY'.
           CALL 'SETTLE'.
           CALL 'IVGEN'.
           CALL 'RANDKEY'.
           CALL 'RCAUDIT'.
           CALL 'AUDITLOG'.
           CALL 'OBFUSC'.
           CALL 'DAILYRPT'.
       9000-ERRORS SECTION.
       9000-FAIL.
           CALL 'ERRHNDL' USING ICSF-RC ICSF-RS.
           STOP RUN.
