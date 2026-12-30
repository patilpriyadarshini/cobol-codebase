       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBFUSC.
      * "Protects" customer names without ICSF: a substitution table
      * and calls to in-house scrambling routines.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OB-TEXT          PIC X(40).
       01  OB-NAME          PIC X(40).
       01  OB-FLAG          PIC X     VALUE 'Y'.
       01  OB-PGM           PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT OB-TEXT.
           ACCEPT OB-NAME.
      *EXPECT CRYPTO-008 substitution cipher
           INSPECT OB-TEXT CONVERTING
                   'ABCDEFGHIJKLMNOPQRSTUVWXYZ'
                TO 'QWERTYUIOPASDFGHJKLZXCVBNM'.
      *EXPECT CRYPTO-008 in-house routine SCRAMBLE
           CALL 'SCRAMBLE' USING OB-TEXT.
      *EXPECT CRYPTO-008 in-house routine XCRYPT
           CALL 'XCRYPT' USING OB-TEXT.
           MOVE 'ENCRYPTX' TO OB-PGM.
      *EXPECT CRYPTO-008 dynamic CALL that resolves to ENCRYPTX
           CALL OB-PGM USING OB-TEXT.
      *EXPECT-NOT CRYPTO-008 two-character flag translation
           INSPECT OB-FLAG CONVERTING 'YN' TO '10'.
      *EXPECT-NOT CRYPTO-008 upper-casing is not a cipher
           INSPECT OB-NAME CONVERTING
                   'abcdefghijklmnopqrstuvwxyz'
                TO 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.
      *EXPECT CRYPTO-008 ROT13
           INSPECT OB-TEXT CONVERTING 'ABCDEFGHIJKLM'
                TO 'NOPQRSTUVWXYZ'.
      *EXPECT CRYPTO-008 upper-casing that also swaps Y and Z
           INSPECT OB-NAME CONVERTING
                   'abcdefghijklmnopqrstuvwxyz'
                TO 'ABCDEFGHIJKLMNOPQRSTUVWXZY'.
           GOBACK.
