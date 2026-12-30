# crypto-e2e: end-to-end corpus for cobol-crypto-scan

A small payments application (19 programs, 5 copybooks) with known cryptographic flaws and look-alikes that must not be reported. `CryptoEndToEndTest` runs `cobol-tac` and then `cobol-crypto-scan` on this folder and compares the findings with the markers written in the sources.

To run the same thing by hand:

```sh
java -jar target/cobol-tac.jar -i src/test/resources/crypto-e2e -o out/e2e-in \
     --emit symbols,tac,cfg,dfg,callgraph --json
java -jar target/cobol-crypto-scan.jar -i out/e2e-in -o out/e2e
```

## Markers

A marker is a comment line (column 7 `*`) placed directly above the statement it is about. The marker names the rule, and can add a reason:

```cobol
      *EXPECT CRYPTO-003 key in a VALUE clause
      *EXPECT-NOT CRYPTO-004 the IV comes from CSNBRNGL
           CALL 'CSNBSYE' USING ...
```

A marker applies to the next line that is neither blank nor a comment. That is the first line of the statement the finding points at: the CALL, DISPLAY, WRITE, REWRITE or INSPECT. Markers can stack.

| Marker | The test passes when |
|---|---|
| `EXPECT <rule>` | the rule reports a finding at that line, in reachable code |
| `EXPECT-NOT <rule>` | the rule reports nothing at that line |
| `KNOWN-FN <rule> <reason>` | nothing is reported. This marks a limit of the scanner. When the finding starts to appear, the test fails, and the marker should become `EXPECT`. |
| `KNOWN-FP <rule> <reason>` | the finding **is** reported. This marks a wrong report. When it goes away, the test fails, and the marker should be removed. |
| `EXPECT-UNREACHABLE <rule>` | the finding is dropped by default (and counted in `droppedUnreachable`), and is reported with `reachable: false` under `--include-unreachable` |

Any finding at a line without a marker for its rule fails the test.

Keep to fixed format: code in columns 8–72 only.

## Programs

| Program | What it shows | Rules |
|---|---|---|
| PAYMAIN | Driver: SECTIONs, PERFORM THRU, GO TO, EVALUATE, static calls, and a dynamic `CALL WS-PGM` that resolves to PAYENCR / PAYDECR | none |
| PAYENCR | Correct use: CKDS label set by COPY REPLACING, IV from CSNBRNGL, every RC tested. Also has back-to-back COPY statements. | none |
| PAYDECR | Correct use: the IV comes from the caller's CSNBRNGL, and the RC is tested by EVALUATE | none |
| ERRHNDL | Error handler. Passing an RC here counts as testing it. | none |
| LEGACYDES | CSNBENC / CSNBDEC, the first with an IV of LOW-VALUES | 001, 004 |
| CARDTOK | TDES moved in on one EVALUATE branch; ECB built by STRING; ECB from a group item. Traps: AES-GCM, DES in the clear text, DES in a DISPLAY. | 001, 002 |
| HASHPIN | CSNBOWH with SHA-1 (VALUE), MD5 (MOVE), and SHA-1 in a two-keyword rule array built by group MOVE. Traps: SHA-256, MD5 in the hashed text. | 001 |
| BATCHKEY | Hard-coded keys: VALUE clause, MOVE on one path, STRING of literals, copybook VALUE. Known FN: key held in an OCCURS table. Traps: CKDS label, ACCEPT, READ INTO, CSNBKGN, CSNBRNGL. | 003 |
| SETTLE → SETLKEY → KEYCORE | A literal key (by reference and BY CONTENT) handed down two program levels and used in KEYCORE | 003 |
| TOKVAULT, KEYLOAD | KEYLOAD writes a literal into the key it is passed, and TOKVAULT then encrypts with it | 003 |
| IVGEN | IV from ZEROS, from a numeric literal, and from CURRENT-DATE. Trap: an IV from CSNBRNGL. | 004 |
| RANDKEY | FUNCTION RANDOM into the key (through two fields) and into the IV. Trap: RANDOM used for audit sampling. | 005 |
| RCAUDIT | RC overwritten by the next call; RC reset before the test; CSNBRNG RC never tested. Traps: IF, EVALUATE, error handler, a copy that is tested. | 006 |
| AUDITLOG | Key on DISPLAY, in a WRITE and a REWRITE record, and in a STRING-built line; a field that is a label on one path and a literal key on the other, used as a key and DISPLAYed. Traps: key length, RC, DISPLAY of a CKDS label. | 003, 007 |
| OBFUSC | Substitution-table INSPECT, ROT13, upper-casing with Y and Z swapped; SCRAMBLE, XCRYPT, and a dynamic call to ENCRYPTX. Traps: a 2-character INSPECT, plain upper-casing. | 008 |
| DAILYRPT | A paragraph after GOBACK that nothing performs, and a nested program (RPTNEST) that nothing calls | unreachable 001, 008 |

Copybooks:
- **ICSFPARM**: shared ICSF arguments.
- **CRYPTWS**: the rule array as `RA-ALG` / `RA-MODE`, and the IV group.
- **KEYLBL**: a CKDS label, `:LBL:` filled in by REPLACING.
- **LEGACYK**: a hard-coded key.
- **LOGREC**: the log record.

Only positions in `src/main/resources/crypto/apis.yaml` matter. CSNBOWH is catalogued up to position 8 (rule array 6, text 8) and CSNBRNG up to 4; their later arguments follow the usual ICSF shape, but no expectation depends on where those sit.

A top-level program that nothing calls is a call-graph root, and so counts as reachable. That is why the uncalled case uses a nested program.
