       IDENTIFICATION DIVISION.
       PROGRAM-ID. DAILYRPT.
      * Daily report. Keeps a retired export paragraph that nothing
      * performs, and a nested program that nothing calls.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY ICSFPARM.
       COPY KEYLBL REPLACING ==:LBL:== BY =='PAY.EXPORT.DES.KEY'==.
       01  RP-IV            PIC X(8).
       01  RP-RULE-CNT      PIC S9(9) COMP VALUE 1.
       01  RP-RULE          PIC X(8)  VALUE 'CBC     '.
       01  RP-TEXT-LEN      PIC S9(9) COMP VALUE 64.
       01  RP-PAD           PIC S9(9) COMP VALUE 0.
       01  RP-CHAIN         PIC X(18).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY 'DAILY CRYPTO REPORT'.
           GOBACK.
       OLD-EXPORT-PARA.
      *EXPECT-UNREACHABLE CRYPTO-001 DES export nobody performs
           CALL 'CSNBENC' USING ICSF-RC ICSF-RS EXIT-LEN EXIT-DATA
                KEY-LABEL RP-TEXT-LEN CLEAR-TEXT RP-IV
                RP-RULE-CNT RP-RULE RP-PAD RP-CHAIN CIPHER-TEXT.
           IF ICSF-RC NOT = 0 DISPLAY 'EXPORT FAILED' END-IF.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTNEST.
      * Old helper, no longer called.
       PROCEDURE DIVISION.
       NEST-PARA.
      *EXPECT-UNREACHABLE CRYPTO-008 routine in uncalled nested program
           CALL 'DECRYPTX'.
           GOBACK.
       END PROGRAM RPTNEST.
       END PROGRAM DAILYRPT.
