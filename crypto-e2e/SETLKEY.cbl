       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLKEY.
      * Middle layer: copies the caller's key and passes it on.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-KEY           PIC X(64).
       LINKAGE SECTION.
       01  LK-KEY           PIC X(64).
       01  LK-DATA          PIC X(64).
       PROCEDURE DIVISION USING LK-KEY LK-DATA.
       MAIN-PARA.
           MOVE LK-KEY TO WS-KEY.
           CALL 'KEYCORE' USING WS-KEY LK-DATA.
           GOBACK.
