       IDENTIFICATION DIVISION.
       PROGRAM-ID. KEYLOAD.
      * "Loads" the vault key: returns a constant to the caller.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-KEY           PIC X(64).
       PROCEDURE DIVISION USING LK-KEY.
       MAIN-PARA.
           MOVE 'VAULTMASTERKEY01' TO LK-KEY.
           GOBACK.
