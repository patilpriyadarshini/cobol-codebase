       IDENTIFICATION DIVISION.
       PROGRAM-ID. ERRHNDL.
      * Common error handler: callers pass the ICSF return and reason
      * codes here, which counts as testing them.
       DATA DIVISION.
       LINKAGE SECTION.
       01  EH-RC            PIC S9(9) COMP.
       01  EH-RS            PIC S9(9) COMP.
       PROCEDURE DIVISION USING EH-RC EH-RS.
       MAIN-PARA.
           IF EH-RC NOT = 0
              DISPLAY 'ICSF ERROR RC=' EH-RC ' RS=' EH-RS
           END-IF.
           GOBACK.
