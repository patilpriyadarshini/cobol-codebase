       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETTLE.
      * Settlement run. Hands a hard-coded key two program levels
      * down: SETTLE -> SETLKEY -> KEYCORE, where it is used.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  STL-KEY          PIC X(64).
       01  STL-DATA         PIC X(64).
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT STL-DATA.
           MOVE 'SETTLEMENTKEY001' TO STL-KEY.
           CALL 'SETLKEY' USING STL-KEY STL-DATA.
           CALL 'SETLKEY' USING BY CONTENT 'SETTLEKEYCONST01'
                                BY REFERENCE STL-DATA.
           GOBACK.
