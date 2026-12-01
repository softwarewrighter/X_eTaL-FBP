# Changes

Every commit, newest first, grouped by day. Times are Pacific, as
committed.

Categories: `feat` new capability, `fix` a bug or wrong behavior,
`refactor` structure without behavior change, `test` tests only,
`build` build and tooling, `lib` a library or a change to one, `docs`
documentation, `plan` saga planning and reordering, `chore`
agentrail bookkeeping (step complete, saga archive), `vendor` a move
of the pinned X_eTaL or X_eTaL-libraries.

## 2026-12-01

- 08:17 `test` audit/a6-mutable-trace.xtl: the trace global is h:trace! (X_eTaL M6: a function changes a global only through a prefixed name; X_eTaL's lint global-assigned-in-function found it and its --fix wrote this). Same output, at this pin and after X_eTaL step 237, which makes a plain name bound in a function the function's own.

## 2026-11-30

- 17:52 `chore` Complete step 9 (explorer-cli).
- 17:21 `lib` Explorer (step 9): the Classical FBP Explorer (the research, p. 71), Generate -> Transform -> Filter -> Collect on the standard components, each process at its own rate (transform, filter and collect paced by a private wrapper taking at most rate payloads a tick, fractions carried), each connection with its own capacity, all blocking. `ex:e_xplore (count, rates, caps)`, `ex:n_etwork`, `ex:c_omponents`, `ex:t_able` (occupancy per tick, through X_eTaL-libraries' Format), `ex:s_ummary`, `ex:d_raw!` (a chart, `[]S_HOW`), `ex:c_ollected`, `ex:f_inishedAt`, `ex:p_eak`, `ex:f_ull`, `ex:c_apacities`; refusals bad-rate, bad-capacity, bad-count. Tests: the acceptance (deterministic trace and occupancy; a slow collect filling the chain back to generate; a bigger capacity letting upstream finish early without shortening the run; a faster collect; a slow transform), refusals. Demo: the trace, the occupancy table and chart and the summary, then a capacity and a rate changed. The live demo leads with it. README: the explorer section, the libraries table, the status.
- 17:21 `fix` Scheduler: a run was called stuck on a tick where a component with a rate below one (`co:g_enerate` or `co:t_hrottle` at 0.5) ran, took and sent nothing while building credit. Such a tick is now traced as the new event `sc:Waited` ("waited, pacing itself") and is not stuck. Reviewed baseline changes: the Scheduler's pinned types (`sc:Waited` added; `sc:s_tep` and `sc:r_un` now infer the state as `Match a` rather than `Never`) and a refusal's line number; a Components network test for a half-rate source added.
- 17:21 `docs` docs/plan.md: step 9 done, Saga 2 (structure) planned as six steps (substreams, composites, feedback, selective receipt, deadlock, array ports); the microservices section's step numbers corrected. docs/audit.md names the current X_eTaL pin (bcdd353).

## 2026-11-29

- 17:49 `fix` The live demo's footer as the X_eTaL live demo and its siblings (X_eTaL-microservices, X_eTaL-games) show it: copyright, MIT License, Repository, the X_eTaL commit, the build (host, sha, time); the extra X_eTaL live demo link and X_eTaL-libraries sha removed; their footer style. The logo is this repository's own color from X_eTaL's set (`images/xetal-logo-violet.png`, unused by the siblings). build.rs watches `.git/logs/HEAD`, so the footer shows the commit built (as X_eTaL-microservices found).
- 17:49 `chore` Complete step 8 (live demo); complete step 7 (components).
- 17:43 `feat` The live demo (step 8): `site/`, a Rust/WebAssembly app (Yew, trunk) after X_eTaL-libraries' site, embedding every library here and the X_eTaL-libraries sources at build time; each library's demos run and edit in the browser on the bundled X_eTaL, beside its reference, source and types; a landing page leading to the Components pipeline. Footer as the other live demos': copyright, MIT License, Repository, X_eTaL and X_eTaL-libraries shas, build host, sha and time. `just serve` (port 8487), `pages`, `serve-pages`, `publish` (the gh-pages branch), `test-site` (every demo through the browser's engine as recorded, the pinned types, the catalog); the gate runs the site's tests, its wasm32 check and the pages build. README: the live demo link and section.
- 17:29 `plan` The live demo moved ahead as step 8 (renamed from network-dsl); the network DSL re-added as step 11, after the explorer.
- 17:25 `lib` Components (step 7): the standard components as closures made from their parameters, each a Scheduler step function: `co:g_enerate (start, step, count, rate)` (fractional rates), `co:c_ollect`, `co:t_ransform f`, `co:f_ilter p`, `co:t_hrottle rate`, `co:b_atch (size, f)` (the last batch short), `co:c_opy` (onto every output port), `co:m_erge` (fair, port by port), `co:r_outer f`, and `co:f_resh` for the empty initial states. Each takes only what it can send, so backpressure passes upstream, and finishes when its inputs close and drain. Tests: each component alone, each in a network (pipeline, copy, merge, router, batch, throttle), refusals. Demo: Generate -> Throttle -> Transform -> Filter -> Collect. Ask X4 (a bug): a `Num a => a -> Int` function in a lambda given to a closure-making function fixes its argument to Int; probe A11 pins it; workaround `f_loor 0.0 + v`.
- 17:25 `chore` Complete step 6 (scheduler).
- 10:37 `chore` Step 10 (xetal-bump-bcdd353) added and closed against d8e08f3 (pin move) and dd8ab73 (X2 workarounds removed); the cursor stays on step 7.
- 10:37 `lib` Ask X2 landed at bcdd353: Packets uses the built-ins, `e_nlist` for the raze in `ip:a_udit` and its helper `h:w_here` (the reduce-based `h:r_aze` removed) and `w_ithout` in the lifecycle demo (was `(n_ot ids m_ember? back) r_eplicate ids`); every baseline unchanged, lint clean. docs/xetal-asks.md: X2 landed, the known-good commit now bcdd353.
- 10:36 `vendor` X_eTaL pin moved from 04c4c84 to bcdd353 (X_eTaL main 2026-11-29: adds the built-ins w_ithout and e_nlist, ask X2, pads empty text with spaces under t_ake and r_eshape, a help line on error[empty]). Every baseline re-run unchanged (Connections 8, Networks 5, Packets 6, Scheduler 7, audit 13, types included); the gate passes.

## 2026-11-28

- 17:30 `lib` Scheduler (step 6): a deterministic scheduler; components are pure step functions `(state, ins, closed, room) -> (state, used, outs, finished)`, boxed, one per process, with their parameters in the initial state. Each tick every process has a turn in order: deliver what it holds, then run if it has input or its inputs are closed; consumed IPs discarded, outputs made new IPs; what a blocking connection cannot take is held and the process blocked (backpressure); dropped and refused IPs discarded; a process finishes when its inputs close and drain. `sc:s_tart`, `sc:s_tep`, `sc:r_un` (until finished or stuck), status, report (blocked, taking none, no room, waiting), trace and `sc:e_vents`, occupancy per tick, states, held, queues, packets, `sc:a_udit`. Tests: pipeline, backpressure (Block and DropOldest, audited), stuck (a sourceless loop; a consumer that never takes), merge, refusals; test components in tests/lib/Parts.xtl. Demo: a greedy producer held to its consumer's pace.
- 10:58 `chore` Complete step 5 (networks).
- 10:58 `lib` Networks (step 5): networks as data, `(names, ports, connections)`; `nw:p_rocess` with ports from words (`"IN CTRL?"`, `?` optional) and `nw:c_onnect` from `process.PORT` to `process.PORT`, refusing duplicate names, bad names and endpoints, unknown processes and ports, wrong directions, bad capacities and policies, and a second connection from one output (inputs may merge); readers and `nw:l_isting`; `nw:p_roblems` (unconnected required ports, isolated processes); analysis through X_eTaL-libraries' Graphs: adjacency, feedback loops, acyclic?, sources, sinks, reachability. The research's p. 52 order-processing network is a test (accepted, not a DAG, all but audit on a loop) and a demo. Ask X3 (a bug): a guard ending in `[]S_IGNAL` makes a pass-through tuple part infer as `Never`; probe A10 pins it (scripts/test-audit.sh runs `xetal type` for type probes).

## 2026-11-27

- 17:18 `chore` Complete step 4 (packets).
- 17:18 `lib` Packets (step 4): information packets with identity, a table `(kinds, payloads, owners, born)`; `ip:c_reate` (by a process only), `ip:m_ove` and `ip:d_iscard` with ownership checked (no-packet, dropped-packet, not-owner refusals), readers per column, `ip:o_wnedBy`, `ip:a_live`, `ip:d_escribe`; `ip:a_udit` checks the table against the connections' contents (an IP in two places, queued but not owned, lost); bracket IPs (`ip:Open`, `ip:Close`) with `ip:d_epths`, `ip:b_alanced?`, `ip:g_roups`. Demo: five IPs through a Connections connection, audited at each stage. Ask X2: `w_ithout` and `e_nlist`, decided upstream, not in the pin (workarounds named). Plan: payloads are Floats until X1.

## 2026-11-26

- 10:06 `chore` Complete step 3 (connections).
- 10:05 `lib` Connections (step 3): bounded FIFO connections as values, `(capacity, policy, contents, counts)`; `cn:n_ew` (bad-capacity, bad-policy refusals), `cn:s_end`, `cn:r_eceive`, occupancy, room, utilization, `cn:d_escribe` ("3 of 5 slots occupied"), and the four overflow policies (Block, DropOldest, DropNewest, Reject) with counts admitted, blocked, rejected, dropped, delivered. `cn:r_un` runs a producer and a consumer at fixed rates per second; the research's p. 47 experiment is a test (occupancy 4 8 12 16 16 ..., 32 offered IPs not admitted at capacity 16, 16 at capacity 32). Demos: backpressure (table, bars, chart) and the four policies side by side. README: the library table and how another repository pins and imports these libraries; plan: when X_eTaL-microservices can build on them, the time model decided.

## 2026-11-25

- 20:48 `chore` Complete step 2 (capability-audit).
- 20:48 `docs` Capability audit (step 2): docs/audit.md, what the known-good X_eTaL (04c4c84) and X_eTaL-libraries (c7e812e) can do for FBP, each finding a probe in audit/ pinned by reg-rs (scripts/test-audit.sh, now in the gate): tuple state through p_ower and recursion (A1), a vector of boxed step functions applied without dispatch (A2), a million-deep self-call (A3), FIFOs and ring buffers by c_at, d_rop, a_mend and m_od (A4; m_od is maths order), records refused as `record-field` (A5, ask X1's repro), traces pure or by a ! variable (A6), Graphs and Check at the pin (A7), a .xtlm macro parsing `a.OUT -> b.IN [4]` with a located refusal (A8), Plot bars and charts and []G_RID (A9); about 10 microseconds per tick. Nothing blocks Saga 1.
- 18:39 `chore` Complete step 1 (setup).
- 16:51 `build` Scaffold the repository after X_eTaL-libraries: CLAUDE.md (agentrail briefing plus this repository's policy; AGENTS.md links to it), README with copyright and license, this file, justfile and scripts (xetal pinned at 04c4c84 in XETAL_COMMIT, X_eTaL-libraries at c7e812e in LIBRARIES_COMMIT, both cloned into the ignored work/; scripts/xt puts libs/*/src then the pinned libraries on XETAL_PATH; reg-rs library tests, run, new-lib with templates/Library, the gate, American spelling check), .gitignore, pyproject.toml and uv.lock (stdlib only). docs/plan.md from docs/research.pdf, its text and its diagrams (dependency direction p. 64, bounded connection p. 40, backpressure p. 47, port-level network p. 52, phases p. 69, explorer p. 71): decisions F1-F12, acceptance tests, Saga 1 (foundations, 9 steps) and later sagas. docs/xetal-asks.md with X1 (records and sums). The agentrail saga fbp-foundations with its nine steps. The research PDF is kept as archival, not normative.

## 2026-11-24

- 09:47 `chore` Initial commit: an empty README.
