       IDENTIFICATION DIVISION.
       PROGRAM-ID. TOKVAULT.
      * Token vault. Asks KEYLOAD for its key, and KEYLOAD fills it
      * from a literal: the key is hard-coded one call away.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY ICSFPARM.
       COPY CRYPTWS.
       01  TV-KEY           PIC X(64).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL 'KEYLOAD' USING TV-KEY.
           CALL 'CSNBRNGL' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RNG-COUNT RNG-RULE RES-LEN RESERVED
                RND-LEN IV-AREA.
           IF ICSF-RC NOT = 0 PERFORM 9000-FAIL END-IF.
      *EXPECT CRYPTO-003 KEYLOAD writes a literal into the key
           CALL 'CSNBSYE' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                RULE-COUNT RULE-ARRAY KEY-LEN TV-KEY
                PARM-LEN KEY-PARMS BLOCK-SIZE IV-LEN IV-AREA
                CHAIN-LEN CHAIN-DATA CLEAR-LEN CLEAR-TEXT
                CIPHER-LEN CIPHER-TEXT OPT-LEN OPT-DATA.
           IF ICSF-RC NOT = 0 PERFORM 9000-FAIL END-IF.
           GOBACK.
       9000-FAIL.
           CALL 'ERRHNDL' USING ICSF-RC ICSF-RS.
           GOBACK.
