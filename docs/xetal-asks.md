# Asks for X_eTaL

Features X_eTaL-FBP needs that X_eTaL (or X_eTaL-libraries) does not
have yet, and bugs found while building on them. This repository does
not change X_eTaL: each ask is filed here (and taken to `../X_eTaL`),
the library uses the workaround noted below or waits, and the
workaround is removed when the ask lands in the known-good commit
(`XETAL_COMMIT`, now bcdd353; X_eTaL-libraries at `LIBRARIES_COMMIT`,
now c7e812e).

Each entry: status (open, filed, landed, dropped), kind (feature, bug
or speed), which library needs it, why, a minimal repro or example,
and the workaround in use.

| # | Status | Kind | Ask | Libraries | Workaround |
| - | ------ | ---- | --- | --------- | ---------- |
| X1 | open (planned upstream: X_eTaL Saga 29, algebraic data) | feature | Records and sum types: an information packet is a typed record (id, kind, payload, owner), and its kind a closed set of variants (data, open bracket, close bracket, control); a component's effects and results are a closed set of typed outcomes (the research, pp. 10, 23). Today a tuple has no names (TU3) and there are no sums, so packets are columns of an Int table and kinds are Int codes | Packets, Scheduler (planned); repro `audit/a5-records.xtl` (docs/audit.md A5) | Int codes for kinds and a packet table indexed by IP id; payloads are numbers |
| X2 | landed (bcdd353; decided upstream 2026-11-24 as B22 and B23) | feature | `w_ithout` (APL2's without) and `e_nlist` (APL2's enlist, the raze of a box of boxes); both were `error[unknown-builtin]` at the earlier pin 04c4c84 | Packets (`ip:a_udit` razes the connections' contents with `e_nlist`; the lifecycle demo removes the IPs given back with `w_ithout`) | none: the earlier `(n_ot ids m_ember? back) r_eplicate ids` and the raze by reduce (`h:r_aze`) were removed at the pin move, every baseline unchanged |
| X3 | open | bug | A guard ending in an error (`[]S_IGNAL`) makes a tuple part that only passes through infer as `Never`: `u:f_ := { (a, b) -> a < 0 ? "x" []S_IGNAL "y"; (a, b) }` is `Num a => (a, Never) -> (a, Never)`, where without the guard it is `(a, b) -> (a, b)`. Programs still type-check and run, but `xetal type` shows (and the libraries pin) wrong types; repro `audit/a10-never-passthrough.xtl` | Networks (`nw:p_rocess`, `nw:c_onnect`: the connections matrix and the optional column show `Never`) | none needed to run; the types are pinned as they are and the page says so; rebase types.rgt when it is fixed |
| X4 | open | bug | A lambda given to a function that answers a closure is fixed too early: in `'{ v -> f_loor v }`, `f_loor` is `Num a => a -> Int`, and `v` defaults to Int while the closure is made, so applying the closure to Floats is `error[type-mismatch]` (expected Int, found Float). The same lambda applied directly by a function works. Repro `audit/a11-closure-default.xtl` | Components (every component taking a function: transform, filter, router, batch) | fix the argument's type in the lambda: `f_loor 0.0 + v`; the library page names it |
