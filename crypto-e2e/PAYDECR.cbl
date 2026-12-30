       IDENTIFICATION DIVISION.
       PROGRAM-ID. PAYDECR.
      * Decrypts a payment record. The IV comes from the caller, which
      * fills it with CSNBRNGL; the return code is tested by EVALUATE.
      * Clean.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY ICSFPARM.
       COPY CRYPTWS.
       COPY KEYLBL REPLACING ==:LBL:== BY =='PAY.TXN.DATA.KEY01'==.
       LINKAGE SECTION.
       01  LK-IV            PIC X(16).
       01  LK-CIPHER        PIC X(64).
       01  LK-TEXT          PIC X(64).
       PROCEDURE DIVISION USING LK-IV LK-CIPHER LK-TEXT.
       MAIN-PARA.
           MOVE LK-CIPHER TO CIPHER-TEXT.
      *EXPECT-NOT CRYPTO-004 the IV is the caller's CSNBRNGL output
      *EXPECT-NOT CRYPTO-006 tested by EVALUATE
           CALL 'CSNBSYD' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RULE-COUNT RULE-ARRAY KEY-LEN KEY-LABEL
                PARM-LEN KEY-PARMS BLOCK-SIZE IV-LEN LK-IV
                CHAIN-LEN CHAIN-DATA CIPHER-LEN CIPHER-TEXT
                CLEAR-LEN CLEAR-TEXT OPT-LEN OPT-DATA.
           EVALUATE ICSF-RC
              WHEN 0
                 MOVE CLEAR-TEXT TO LK-TEXT
              WHEN OTHER
                 CALL 'ERRHNDL' USING ICSF-RC ICSF-RS
           END-EVALUATE.
           GOBACK.
