      * Rule array (algorithm + mode keywords) and IV layouts.
       01  RULE-ARRAY.
           05  RA-ALG       PIC X(8)  VALUE 'AES     '.
           05  RA-MODE      PIC X(8)  VALUE 'CBC     '.
       01  IV-AREA.
           05  IV-HI        PIC X(8).
           05  IV-LO        PIC X(8).
