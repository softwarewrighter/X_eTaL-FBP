# Asks for X_eTaL

Features X_eTaL-FBP needs that X_eTaL (or X_eTaL-libraries) does not
have yet, and bugs found while building on them. This repository does
not change X_eTaL: each ask is filed here (and taken to `../X_eTaL`),
the library uses the workaround noted below or waits, and the
workaround is removed when the ask lands in the known-good commit
(`XETAL_COMMIT`, now bcdd353; X_eTaL-libraries at `LIBRARIES_COMMIT`,
now c7e812e).

Each entry: status (open, filed, landed, declined, dropped), kind (feature, bug
or speed), which library needs it, why, a minimal repro or example,
and the workaround in use.

| # | Status | Kind | Ask | Libraries | Workaround |
| - | ------ | ---- | --- | --------- | ---------- |
| X1 | declined (X_eTaL D213, TU13, 2026-11-28; its ledger's FBP1) | feature | Records and sum types: an information packet a typed record (id, kind, payload, owner), its kind a closed set of variants (data, open bracket, close bracket, control) (the research, pp. 10, 23). Declined: X_eTaL's types stop at scalars, arrays and tuples, with no records, sums or user-declared types | Packets, Scheduler, Components | Not a workaround but the design (docs/plan.md F13): kinds are Int codes declared with X_eTaL-libraries' Tags (`@ tg:e_num< "Kind: data open close"`: the constants and a name table for printing); packets stay columns (a kind column, payload columns); behavior by kind is a table indexed by the code, not a chain of guards; codes are checked once, where packets enter a component |
| X2 | landed (bcdd353; decided upstream 2026-11-24 as B22 and B23) | feature | `w_ithout` (APL2's without) and `e_nlist` (APL2's enlist, the raze of a box of boxes); both were `error[unknown-builtin]` at the earlier pin 04c4c84 | Packets (`ip:a_udit` razes the connections' contents with `e_nlist`; the lifecycle demo removes the IPs given back with `w_ithout`) | none: the earlier `(n_ot ids m_ember? back) r_eplicate ids` and the raze by reduce (`h:r_aze`) were removed at the pin move, every baseline unchanged |
| X3 | open | bug | A guard ending in an error (`[]S_IGNAL`) makes a tuple part that only passes through infer as `Never`: `u:f_ := { (a, b) -> a < 0 ? "x" []S_IGNAL "y"; (a, b) }` is `Num a => (a, Never) -> (a, Never)`, where without the guard it is `(a, b) -> (a, b)`. Programs still type-check and run, but `xetal type` shows (and the libraries pin) wrong types; repro `audit/a10-never-passthrough.xtl` | Networks (`nw:p_rocess`, `nw:c_onnect`: the connections matrix and the optional column show `Never`) | none needed to run; the types are pinned as they are and the page says so; rebase types.rgt when it is fixed |
| X4 | open | bug | A lambda given to a function that answers a closure is fixed too early: in `'{ v -> f_loor v }`, `f_loor` is `Num a => a -> Int`, and `v` defaults to Int while the closure is made, so applying the closure to Floats is `error[type-mismatch]` (expected Int, found Float). The same lambda applied directly by a function works. Repro `audit/a11-closure-default.xtl` | Components (every component taking a function: transform, filter, router, batch) | fix the argument's type in the lambda: `f_loor 0.0 + v`; the library page names it |
| X5 | open | bug | A top-level definition used before it is written is not generic: its first use fixes its type. `u:f_l := { x -> u:g_en 1.0 c_at x }` above `u:g_en := { x -> x c_at x }` makes `u:g_en` Float-only (`u:g_en "ab"` is `error[type-mismatch]`, expected Float), where the same `u:g_en` written above its first use stays generic. In a library a Float export above a generic helper makes the helper, and every export using it, Float-only. Repro `audit/a13-forward-use.xtl` | Packets (`ip:m_ake` under `ip:c_reate`), Scheduler (its start under `sc:s_tart`), Records | write a generic definition before every definition that uses it at a particular type; each such place says so in a comment |

## Before the next pin move

- X_eTaL M6 (its step 237, 2026-12-01): a name bound in a function is
  the function's own. `audit/a6-mutable-trace.xtl` already writes its
  global `h:trace!` (cdcdec5), so the move needs nothing more there.
- X4 and X5 are not yet in X_eTaL's ledger for this repository (FBP1
  to FBP3 are X1 to X3): take them there.
- A sum-type macro, `tg:s_um<`, is in prototype upstream. When it is
  tested, pushed and in the known-good commits, the kinds declared
  with Tags' `e_num<` move to it, in their own commit; until then
  `e_num<` codes are the design (docs/plan.md F13).
