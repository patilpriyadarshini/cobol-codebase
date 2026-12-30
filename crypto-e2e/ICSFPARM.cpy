      * ICSF call arguments shared by the payments programs.
       01  ICSF-RC          PIC S9(9) COMP.
       01  ICSF-RS          PIC S9(9) COMP.
       01  EXIT-LEN         PIC S9(9) COMP VALUE 0.
       01  EXIT-DATA        PIC X(4).
       01  RULE-COUNT       PIC S9(9) COMP VALUE 2.
       01  KEY-LEN          PIC S9(9) COMP VALUE 64.
       01  PARM-LEN         PIC S9(9) COMP VALUE 0.
       01  KEY-PARMS        PIC X(4).
       01  BLOCK-SIZE       PIC S9(9) COMP VALUE 16.
       01  IV-LEN           PIC S9(9) COMP VALUE 16.
       01  CHAIN-LEN        PIC S9(9) COMP VALUE 32.
       01  CHAIN-DATA       PIC X(32).
       01  CLEAR-LEN        PIC S9(9) COMP VALUE 64.
       01  CLEAR-TEXT       PIC X(64).
       01  CIPHER-LEN       PIC S9(9) COMP VALUE 64.
       01  CIPHER-TEXT      PIC X(64).
       01  OPT-LEN          PIC S9(9) COMP VALUE 0.
       01  OPT-DATA         PIC X(4).
       01  RNG-COUNT        PIC S9(9) COMP VALUE 1.
       01  RNG-RULE         PIC X(8)  VALUE 'RANDOM  '.
       01  RES-LEN          PIC S9(9) COMP VALUE 0.
       01  RESERVED         PIC X(4).
       01  RND-LEN          PIC S9(9) COMP VALUE 16.
