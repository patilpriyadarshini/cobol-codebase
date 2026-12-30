       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCAUDIT.
      * Return-code handling, good and bad. CSNBRNG has only its first
      * four positions catalogued; its other arguments are passed as
      * the service expects but only the return code is relied upon.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY ICSFPARM.
       01  WS-LAST-RC       PIC S9(9) COMP.
       01  RNG-FORM         PIC X(8)  VALUE 'RANDOM  '.
       01  RNG-OUT          PIC X(8).
       01  RA-IV            PIC X(16).
       PROCEDURE DIVISION.
       MAIN-PARA.
      *EXPECT CRYPTO-006 the next call overwrites the return code
           CALL 'CSNBRNGL' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RNG-COUNT RNG-RULE RES-LEN RESERVED
                RND-LEN RA-IV.
      *EXPECT CRYPTO-006 return code reset before it is tested
           CALL 'CSNBRNGL' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RNG-COUNT RNG-RULE RES-LEN RESERVED
                RND-LEN RA-IV.
           MOVE 0 TO ICSF-RC.
           IF ICSF-RC NOT = 0 DISPLAY 'NEVER' END-IF.
      *EXPECT-NOT CRYPTO-006 tested by IF
           CALL 'CSNBRNGL' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RNG-COUNT RNG-RULE RES-LEN RESERVED
                RND-LEN RA-IV.
           IF ICSF-RC NOT = 0 DISPLAY 'RNG FAILED' END-IF.
      *EXPECT-NOT CRYPTO-006 tested by EVALUATE
           CALL 'CSNBRNGL' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RNG-COUNT RNG-RULE RES-LEN RESERVED
                RND-LEN RA-IV.
           EVALUATE ICSF-RC
              WHEN 0 CONTINUE
              WHEN 4 DISPLAY 'RNG WARNING'
              WHEN OTHER DISPLAY 'RNG FAILED'
           END-EVALUATE.
      *EXPECT-NOT CRYPTO-006 passed to the error handler
           CALL 'CSNBRNGL' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RNG-COUNT RNG-RULE RES-LEN RESERVED
                RND-LEN RA-IV.
           CALL 'ERRHNDL' USING ICSF-RC ICSF-RS.
      *EXPECT-NOT CRYPTO-006 copied, then the copy is tested
           CALL 'CSNBRNGL' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RNG-COUNT RNG-RULE RES-LEN RESERVED
                RND-LEN RA-IV.
           MOVE ICSF-RC TO WS-LAST-RC.
           IF WS-LAST-RC > 4 DISPLAY 'RNG FAILED' END-IF.
      *EXPECT-NOT CRYPTO-006 CSNBRNG return code is tested
           CALL 'CSNBRNG' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RNG-FORM RNG-OUT.
           IF ICSF-RC NOT = 0 DISPLAY 'RNG FAILED' END-IF.
      *EXPECT CRYPTO-006 CSNBRNG return code is never tested
           CALL 'CSNBRNG' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RNG-FORM RNG-OUT.
           GOBACK.
