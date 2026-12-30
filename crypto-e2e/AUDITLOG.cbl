       IDENTIFICATION DIVISION.
       PROGRAM-ID. AUDITLOG.
      * Writes the crypto audit trail, and leaks the session key into
      * the console, the log file and the audit file while doing so.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LOG-FILE ASSIGN TO AUDLOG.
           SELECT AUD-FILE ASSIGN TO AUDMST.
       DATA DIVISION.
       FILE SECTION.
       FD  LOG-FILE.
       COPY LOGREC.
       FD  AUD-FILE.
       01  AUD-REC.
           05  AUD-ID       PIC X(8).
           05  AUD-KEYCOPY  PIC X(64).
       WORKING-STORAGE SECTION.
       COPY ICSFPARM.
       COPY CRYPTWS.
       COPY KEYLBL REPLACING ==:LBL:== BY =='PAY.AUDIT.DATA.KEY'==.
       01  AL-KEY           PIC X(64).
       01  AL-KEY2          PIC X(64).
       01  WS-KEY-MODE      PIC X.
       01  WS-LINE          PIC X(80).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LOG-FILE.
           OPEN I-O AUD-FILE.
           CALL 'CSNBRNGL' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RNG-COUNT RNG-RULE RES-LEN RESERVED
                RND-LEN IV-AREA.
           IF ICSF-RC NOT = 0 PERFORM 9000-FAIL END-IF.
           CALL 'CSNBRNGL' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RNG-COUNT RNG-RULE RES-LEN RESERVED
                RND-LEN AL-KEY.
           IF ICSF-RC NOT = 0 PERFORM 9000-FAIL END-IF.
           CALL 'CSNBSYE' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RULE-COUNT RULE-ARRAY KEY-LEN AL-KEY
                PARM-LEN KEY-PARMS BLOCK-SIZE IV-LEN IV-AREA
                CHAIN-LEN CHAIN-DATA CLEAR-LEN CLEAR-TEXT
                CIPHER-LEN CIPHER-TEXT OPT-LEN OPT-DATA.
           IF ICSF-RC NOT = 0 PERFORM 9000-FAIL END-IF.
      *EXPECT CRYPTO-007 the key on the console
           DISPLAY 'DEBUG SESSION KEY ' AL-KEY.
           MOVE 'KEY' TO LOG-TAG.
           MOVE AL-KEY TO LOG-TEXT.
      *EXPECT CRYPTO-007 the key in the log file
           WRITE LOG-REC.
           READ AUD-FILE.
           MOVE AL-KEY TO AUD-KEYCOPY.
      *EXPECT CRYPTO-007 the key in the audit master file
           REWRITE AUD-REC.
           STRING 'SESSION KEY=' AL-KEY DELIMITED BY SIZE
                  INTO WS-LINE.
      *EXPECT CRYPTO-007 the key inside a STRING-built log line
           DISPLAY WS-LINE.
      *EXPECT-NOT CRYPTO-007 the key length is not key material
           DISPLAY 'KEY LENGTH ' KEY-LEN.
      *EXPECT-NOT CRYPTO-007 the return code is not key material
           DISPLAY 'LAST RC ' ICSF-RC.
           CALL 'CSNBSYE' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RULE-COUNT RULE-ARRAY KEY-LEN KEY-LABEL
                PARM-LEN KEY-PARMS BLOCK-SIZE IV-LEN IV-AREA
                CHAIN-LEN CHAIN-DATA CLEAR-LEN CLEAR-TEXT
                CIPHER-LEN CIPHER-TEXT OPT-LEN OPT-DATA.
           IF ICSF-RC NOT = 0 PERFORM 9000-FAIL END-IF.
      *EXPECT-NOT CRYPTO-007 a CKDS label names a key but is no secret
           DISPLAY 'ENCRYPTED UNDER ' KEY-LABEL.
           ACCEPT WS-KEY-MODE.
           IF WS-KEY-MODE = 'F'
              MOVE 'AUDITFALLBACKKEY' TO AL-KEY2
           ELSE
              MOVE 'PAY.AUDIT.ALT.KEY' TO AL-KEY2
           END-IF.
      *EXPECT CRYPTO-003 the fallback path uses a literal key
           CALL 'CSNBSYE' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RULE-COUNT RULE-ARRAY KEY-LEN AL-KEY2
                PARM-LEN KEY-PARMS BLOCK-SIZE IV-LEN IV-AREA
                CHAIN-LEN CHAIN-DATA CLEAR-LEN CLEAR-TEXT
                CIPHER-LEN CIPHER-TEXT OPT-LEN OPT-DATA.
           IF ICSF-RC NOT = 0 PERFORM 9000-FAIL END-IF.
      *EXPECT CRYPTO-007 a label on one path, a literal key on the other
           DISPLAY 'KEY IN USE ' AL-KEY2.
           CLOSE LOG-FILE AUD-FILE.
           GOBACK.
       9000-FAIL.
           CALL 'ERRHNDL' USING ICSF-RC ICSF-RS.
           GOBACK.
