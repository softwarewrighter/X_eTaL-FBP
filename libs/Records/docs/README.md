# Records

The standard record: every payload of a run is of one type, whatever
it holds, so FBP networks work on X_eTaL data (docs/plan.md, F17).

```
"rc:" u_se< "Records"
```

Put each library's `src/` directory on `XETAL_PATH`, and
X_eTaL-libraries' too (`scripts/xt` does both; see the
[README](../../../README.md)); `rc:` is the recommended alias. It
imports X_eTaL-libraries' Strings and Tags.

## The record

X_eTaL's boxes hold one type, so all the payloads of a run are of one
type. A record is

```
(envelope, (lengths, ints, floats, texts))
```

| Part | Holds |
| ---- | ----- |
| envelope | an Int vector: its first entry the id of the body's schema (more envelope fields come later: trace id, class, deadline) |
| lengths | how many values each field has, in schema order (1 for a scalar) |
| ints, floats, texts | the values, pooled by base type, field after field (texts boxed) |

A field is a scalar or an array of one base type: Int, Float or text
(a Bool is an Int). So `("SMITH", "SALES", 50000, 1.5 2.5)` and
`("DOE", "SALES", 60000, 0 r_eshape 0.0)` are records of one type, and
so is a record of another schema: one run carries them all.

## Schemas

A schema is written as text, its name, a colon, then its fields as
`name:type`, the types `int`, `ints`, `float`, `floats`, `text` and
`texts` (an `s` for an array):

```
employee: name:text dept:text salary:int v:floats
```

Its id is a hash of that text (written one way), so a schema read
twice, by the macro or at run time, has one id.

```
(emp, pack, unpack) := @ rc:s_chema< r"employee: name:text dept:text salary:int v:floats"
r := (pack)_ ("SMITH", "SALES", 50000, 1.5 2.5)
(name, dept, salary, v) := (unpack)_ r
```

The macro reads the schema when the program is compiled and answers
the schema, `pack` (the tuple to a record) and `unpack` (a record to
the tuple). In the tuple a text is a Char vector, an int an Int,
floats a Float vector, texts a box of texts; a schema of one field
packs and unpacks the value itself.

What is wrong is refused as early as it can be:

| When | What | Refused |
| ---- | ---- | ------- |
| compiling, by the macro | a schema written wrong | `error[bad-schema]` (no name and colon, no field), `error[bad-name]`, `error[bad-field]` (not `name:type`), `error[bad-type]`, `error[duplicate-field]` |
| compiling, by the type checker | a stage written for another tuple, a field of another base type | `error[type-mismatch]` |
| running | a record of another schema unpacked; a scalar given several values | `error[bad-schema]`; `error[bad-field]` |

## Functions

| Function | What |
| -------- | ---- |
| `@ rc:s_chema< r"..."` | the macro: `(schema, pack, unpack)` |
| `rc:s_chema text` | a schema read at run time, as the macro reads it (same refusals) |
| `rc:n_ame s`, `rc:i_d s`, `rc:f_ields s`, `rc:b_ases s`, `rc:a_rrays s` | a schema's name, id, field names (boxed), base types, whether each is an array |
| `rc:d_escribe s` | the schema as text |
| `rc:Int`, `rc:Float`, `rc:Text`, `rc:Bases` | the base types, 1 to 3, and their names |
| `rc:e_nvelope r`, `rc:b_ody r` | a record's two parts |
| `rc:s_chemaOf r` | the id of the schema it says it has |
| `s rc:i_s? r`, `s rc:c_heck r` | whether it has schema s; it, or `error[bad-schema]` |
| `(s, name) rc:i_nts r`, `rc:f_loats r`, `rc:t_exts r` | a field read by name at run time (`error[no-field]`, `error[bad-field]` for another base type) |
| `s rc:s_how r` | the record as text, `SMITH SALES 50000 1.5 2.5` |
| `rc:n_one @` | no records: the payload column a run of records starts from (`sc:s_tartWith`, `co:f_reshOf`) |
| `(unpack, f) rc:p_er` | a function of a box of records answering f for each unpacked: for `co:f_ilter` (1 or 0) and `co:r_outer` (a port) |
| `(unpack, f, pack) rc:l_ift` | a function of a box of records answering a box of records, f's answer for each packed: for `co:t_ransform`; pack may be another schema's |

## Running records

The Scheduler's `sc:s_tartWith` runs a network on payloads of any type,
and the Components that do no arithmetic on their state take them:
`co:s_upply` (a source sending the records its state holds), filter,
transform, copy, merge, router and collect.

```
fs := (e_nclose co:s_upply 1) c_at (e_nclose co:f_ilter rc:p_er (unpack, '{ (n, d, s, v) -> "SALES" m_atch d })) c_at e_nclose co:c_ollect @
ps := '{ f -> sc:e_very sc:p_lain d_isclose f } m_ap fs
ss := (e_nclose staff) c_at co:f_reshOf (2 t_ake fs, rc:n_one @)
r := 30 sc:r_un sc:s_tartWith (n, ps, ss, rc:n_one @)
```

The inferred types are pinned in `../tests/types.out`. Where they show
`Never`, or a field reader answering any type, that is an X_eTaL
inference bug (docs/xetal-asks.md, X3); the readers answer Ints,
Floats or boxed texts.

## Not yet

These are the simplifying assumptions of this first version. The path
past them is planned (docs/plan.md, F17):

- each stream carries one schema;
- stages do not yet declare the schemas they take, so a misfit
  between stages is found by the type checker or at run time;
- there is no policy for a record of an unsupported schema: it is
  refused;
- tuples do not nest.

## Examples

From `../tests/basics.xtl`:

```
      emp rc:s_how r
SMITH SALES 50000 1.5 2.5
      tg rc:s_how t
7 red green blue 3 1 2
      _ := '{ b -> p_rint! pay rc:s_how d_isclose b } m_ap monthly
SMITH 4166.666666666667
DOE 5000.0
JONES 6250.0
```

From `../tests/schema-wrong-tuple.xtl`, a filter written for a pair:

```
error[type-mismatch]: expected a tuple of 4, found a tuple of 2
```

## Demos

- [`demos/payroll.xtl`](../demos/payroll.xtl): employees as
  variable-length records (hours per week, skills) through supply,
  filter, transform into another schema, and collect, run on the
  Scheduler; every IP accounted for.

## Provenance

Written for X_eTaL-FBP. The demo follows the employee records of CMS
Pipelines (after sw-comp-history/pipelines-rs, whose records are
fixed 80-byte card images as on the mainframe); here a record is
X_eTaL data of variable length.
