# Records

The standard record, so FBP networks work on X_eTaL data: an envelope
naming the body's schema, and a body of Int, Float and text fields,
each a scalar or an array, so records of different lengths, and of
different schemas, are of one type and travel through one run. A
schema is written once as text; the macro `rc:s_chema<` reads it when
the program is compiled and writes pack and unpack, so a stage is an
X_eTaL function on the record's own tuple, and one written for
another tuple does not compile.

```
"rc:" u_se< "Records"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Records.xtl`, and its macro, `Records.xtlm` |
| [`docs/`](docs/README.md) | the reference: the record, schemas, every function, examples |
| [`demos/`](demos/) | a payroll network over variable-length employee records |
| [`tests/`](tests/) | reg-rs baselines: the test programs, what the macro and the type checker refuse (`schema-*.xtl`), the pinned export types (`types.rgt`) and the demo (`demo-*.rgt`) |

```bash
just demo Records payroll   # run the demo
just run Records            # run its test programs
just test-lib Records       # check every baseline
```
