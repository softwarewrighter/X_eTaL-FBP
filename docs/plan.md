# X_eTaL-FBP -- plan

Flow-Based Programming (J. Paul Morrison's classical FBP) in X_eTaL:
information packets, components and processes, named ports, bounded
connections with backpressure, networks defined apart from the
components they connect, and a deterministic scheduler that runs them,
all written in X_eTaL as libraries other repositories can import.

This document holds the architecture decisions, the roadmap (sagas and
steps) and the open questions. User-facing docs (README, library pages)
say what and how; saga and step talk lives only here.

Sources: `docs/research.pdf` (archival, NOT normative: the design
conversation that proposed this repository, text and diagrams), J. Paul
Morrison's *Flow-Based Programming* (1994; 2nd edition 2010), his FBP
web site and his 2005 paper *Patterns in Flow-Based Programming*.

## Where this repository sits

From the research's repository diagram (p. 64): dependencies point
down only.

```
X_eTaL-microservices   Richardson: services, deployment, operations
        |  (may depend on X_eTaL-FBP; never the other way)
X_eTaL-FBP             Morrison: networks, components, ports, streams, simulation
        |
X_eTaL-libraries       reusable algorithms (Check, Graphs, ...)
X_eTaL-extensions      Rust mechanisms (I/O, networking, async scheduling), later
        |
X_eTaL core            language, macros, types
```

FBP has uses well beyond microservices (the research, p. 66: ML and
GPU pipelines, audio synthesis, FPGA dataflow, embedded systems), so
nothing here may name a service, a deployment or a host. The
microservices repository adds service boundaries, transports and
operations on top of the networks defined here.

## Architecture decisions

| # | Decision |
| - | -------- |
| F1 | Classical FBP is the model (Morrison): independently executing processes, communicating only through information packets (IPs) sent over bounded connections between named ports; the network is defined outside the components, which never name their neighbors. |
| F2 | X_eTaL first. Everything is X_eTaL libraries (`libs/<Name>/`, laid out as X_eTaL-libraries lays its libraries out: `src/`, `tests/` with reg-rs baselines, `docs/README.md`, `demos/`, `README.md`), so a downstream repository puts `libs/*/src` on `XETAL_PATH`. Rust mechanisms (a real asynchronous runtime, sockets) belong in X_eTaL-extensions, generally reusable X_eTaL in X_eTaL-libraries; FBP-specific code, and code that X_eTaL-microservices will reuse, stays here. |
| F3 | Simulate first: the first scheduler is deterministic, in discrete ticks on a virtual clock, a pure function from a network state to the next (the research's "functional core"): every run is repeatable, testable by a golden and replayable. Effects (printing, drawing) happen only at the edges of a program. An asynchronous runtime comes later as another backend for the same networks. |
| F4 | A network is data: immutable tables of processes, ports and connections (source process and port, destination process and port, capacity, overflow policy), as the research's port-level multigraph (p. 52, p. 54). The adjacency matrix is derived from them for analysis (reachability, feedback loops, unreachable processes). |
| F5 | An IP has an identity: IPs are Int ids into a packet table (payload, kind, owner, creation tick), so ownership and lifetime are explicit (Morrison: an IP is owned by exactly one process or connection at a time, and must be sent or dropped). Payloads are numbers (X_eTaL has no records or sums: ask X1 was declined, see F13). |
| F6 | A connection is a bounded FIFO with a positive capacity. Its overflow policy is explicit: block the producer (the default, backpressure), drop oldest, drop newest, or reject (the research, pp. 46-48). Persistent and rerouting connections are microservices' concern. |
| F7 | A component is a pure step function, `(state, inputs) -> (state, outputs)`, of one type for every component, held boxed in a vector (boxes of functions work at the known-good commit, docs/audit.md), so the scheduler stays ordinary X_eTaL with no dispatch on a kind. Parameters come from initial information packets (IIPs). A composite component is a subnetwork with exported ports, flattened before it runs. |
| F8 | Ports are named and directed. The research's bounded-connection diagram (p. 40) is the model: a producer with `OUT` and `ERR` output ports, a consumer with `IN` and `CTRL` input ports, each connection with its own capacity. Array ports (indexed ports) follow. |
| F9 | Macros only where they solve a problem a function cannot (X_eTaL-libraries' rule): a network DSL (`n_etwork<`) that checks names and builds the tables when the program is compiled is warranted; a macro for each component is not. |
| F10 | Missing X_eTaL features and X_eTaL bugs go in `docs/xetal-asks.md`; X_eTaL is not changed from here, and a workaround is named, not hidden. |
| F11 | Demos teach: each shows the X_eTaL source, the tables and the intermediate arrays, as the other X_eTaL explorers do. The first is the Classical FBP Explorer (the research, p. 71): Generate -> Transform -> Filter -> Collect, with rates, capacities, packets and scheduling events visible. A browser page comes after the command-line version, and shows only what X_eTaL prints or draws. |
| F13 | Kinds are Int codes, by design (X_eTaL D213/TU13: its types stop at scalars, arrays and tuples; ask X1 declined there 2026-11-28). Every closed set of choices (an IP's kind: data, open, close, and later control) is declared with X_eTaL-libraries' Tags, `@ tg:e_num< "Kind: data open close"`, which writes a constant per code and a name table for printing. Packets stay columns: a kind column and payload columns, never a record per IP. Behavior by kind is a table indexed by the code (`kind s_elect table`), not a chain of guards. A code is checked once, where packets enter a component; inside, it is trusted. A sum-type macro (`tg:s_um<`) is in prototype upstream; the declarations move to it once it is tested, pushed and pinned. Probe: docs/audit.md A12. |
| F14 | Kinds reach a component through a second contract, the stream step: `(state, ins, kinds, closed, room) -> (state, used, outs, kinds, finished)`, kinds a box per port beside the payloads. X_eTaL's boxes hold one type, so a run's steps are all of one contract: the Scheduler calls stream steps only, and `sc:p_lain` makes a plain step one (brackets pass around it: leading brackets go to every output port and the step does not run that tick; otherwise it runs on the data before the first bracket). `sc:s_tart` wraps every step so, and a plain network runs exactly as before; `sc:s_tartStreams` takes stream steps. Only the components that make, read or remove brackets are stream steps (group, group by key, ungroup, collate, keep). A bracket's payload names its substream (a group's number or key). |
| F15 | A feedback loop ends by quiescence (end of stream through a cycle): after a tick that moved nothing, while every connection is empty and no process holds IPs, an input port fed from its process's own loop (the two reach each other) counts as closed; the loop's processes finish by the ordinary rule and the closing spreads. That tick is a grace tick: the run is stuck only if it moves nothing too. Nothing is added to the run or to the components: closed is computed from the trace, the connections and the network. Morrison ends a loop the same way, when every process on it is idle and its connections are empty. |
| F16 | Selective receipt by a selector: a process's step is paired with a selector, a function of its state answering a mask of the input ports it reads next (one entry for every port), so what it reads next is decided by its step through its state and needs no new field in the run. The pair is a third contract beside F14's (boxes hold one type): `sc:s_tartSelective` takes pairs, `sc:e_very` makes any stream step one reading every port, and `sc:s_tart`/`sc:s_tartStreams` wrap every step so, unchanged in behavior. The process runs when a selected port has input or every selected port is closed (Morrison's receive returning end of stream); unselected ports look empty and open to it; it finishes by the ordinary rule on all its ports. A port named `CTRL` (F8, p. 40) is read before data: while IPs wait there and it is selected, the process is offered only it. The name, not a new column, marks it, until port contracts (step 8) give ports a column. |
| F17 | Payloads are X_eTaL data, in one standard record (decided with the user, 2026-12-05). Boxes hold one type, so a run's connections carry one payload type; rather than one type per run, every record has the same type and says what it holds. A record has two parts: an envelope and a body. The envelope names the body's schema (later it holds more: X_eTaL-microservices' trace id, class, deadline and idempotency key, step 9). The body holds the values pooled by base type, Int, Float and text (Bool is an Int): a field is a scalar or an array of one base type, so a variable-length record such as `("SMITH", "SALES", 50000, 1.5 2.5)` is one body. A schema names the fields, each with its base type and whether it is a scalar or an array; schemas are data, a table beside the network's. Pack and unpack between a body and the user's own tuple are written by a macro from the schema's text (`name:text dept:text salary:int v:floats`), so a stage is still a function on `(name, dept, salary, v)`. Packets, the Scheduler and Components are generic in the payload type, so a run of Floats is unchanged and a run of records works the same way. Simplifying assumptions first (steps 5 and 6): a stream carries one schema, declared where it starts; a stage declares the schemas it accepts and the schema it sends. An illegal composition is refused as early as it can be: by the macro, when the program is compiled (schemas declared by name in the text, `pi:s_chema<`, and the `PIPE ... ?` text checked stage by stage, the refusal naming the stage, as `nw:n_etwork<` names a line); by X_eTaL's type checker (pack and unpack written from a schema give the user's tuple its types, so a stage function written for another tuple does not compile); when a network built by code at run time is configured, before it runs; and only then at run time, a record of another schema stopping the run (`error[bad-schema]`). The path to the general case, each a step of its own when needed: variant streams (several schemas on one stream, each record's envelope saying which, a stage choosing by it); a policy per stage for a record of a schema it does not support, configured, not coded: fail (the default), skip (pass it on untouched), drop (discard and count) or route (to an `ERR` port); schemas as port contracts (step 10); envelope metadata carried by the Scheduler (step 9); nested tuples (a schema whose field is a schema); schema versions. The demo is CMS Pipelines (after sw-comp-history/pipelines-rs, which used fixed 80-byte records as on the mainframe): pipelines of stages that are X_eTaL functions on records, built from X_eTaL code and by a `PIPE ... ?` macro, run as FBP networks. Supersedes F5's "payloads are numbers"; F13's Int kinds stand. |
| F12 | Pinned upstreams: X_eTaL at `XETAL_COMMIT` (work/xetal, bin/xetal) and X_eTaL-libraries at `LIBRARIES_COMMIT` (work/libraries), both clones gitignored, moved only at a saga start or when an ask lands, in a commit of their own. |

## Acceptance tests taken from the research

- Backpressure (p. 47): a producer offering 12 IPs per second into a
  connection of capacity 16 drained by a consumer taking 8 per second
  fills it by second 4 (occupancy 4 8 12 16 16 ...), and over 12
  seconds 32 offered IPs are not admitted (4 per second for the 8
  seconds the connection is full), utilization 100%; raising the
  capacity delays saturation but does not remove the mismatch.
- The bounded connection (p. 40): a connection reports its occupancy
  ("3 of 5 slots occupied"), and a process's two output ports feed two
  independent connections.
- The order-processing network (p. 52): a port-level network with
  feedback paths, several input ports per process and capacities per
  connection is accepted, validated and its feedback loops found; it is
  not a DAG.
- The Classical FBP Explorer (p. 71): Generate -> Transform -> Filter
  -> Collect runs deterministically, and changing a rate or a capacity
  changes the trace in the expected way.

## Roadmap

The research's FBP phases (p. 69: research, core semantics, simulator,
components, visualization, overlapping) map onto sagas below. Each
step ends with the gate passing, docs updated, a detailed commit to
`main` pushed, and a report.

### Saga 1 -- foundations (done)

| # | Step | What |
| - | ---- | ---- |
| 1 | setup (done) | Repository scaffolding after X_eTaL-libraries: CLAUDE.md/AGENTS.md with the agentrail briefing, README with copyright and license, CHANGES.md, justfile and scripts (pinned xetal and libraries, reg-rs tests, gate, spelling), this plan, the asks file, the saga. |
| 2 | capability-audit (done) | `docs/audit.md`: probe the known-good X_eTaL for every FBP need (tuples as loop state, boxes of functions, deep recursion, ring buffers by amend, records and sums, streams, effects, macros, drawing), with a small program per finding; record asks. |
| 3 | connections (done) | `libs/Connections`: a bounded FIFO as an array, offer and take, occupancy, the four overflow policies, counts of admitted, blocked and dropped IPs; the p. 47 backpressure acceptance as a test and a demo. |
| 4 | packets (done) | `libs/Packets`: the IP table, create, send, receive and drop with ownership checked (an IP never in two places, never lost), bracket IPs marking substreams. |
| 5 | networks (done) | `libs/Networks`: processes, ports and connections as tables; validation (endpoints exist, an output feeds an input, capacity positive, every required port connected; an output feeds one connection, an input may merge several); the adjacency matrix, reachability, feedback loops (X_eTaL-libraries' Graphs); the p. 52 network as a test. |
| 6 | scheduler (done) | `libs/Scheduler`: components as boxed step functions, IIPs, end of stream, a deterministic tick (each eligible process runs once, in a fixed order), the run's trace as a table (tick, process, event, IP), termination and a deadlock report (no process can run while IPs wait). |
| 7 | components (done) | `libs/Components`: the first standard components (generate, map as `co:t_ransform`, filter, collect, copy, merge, router, batch, throttle), each tested alone and in a network. Components are closures made from their parameters (docs/audit.md A11), so every process starts from an empty state. |
| 8 | live-demo (done) | The live demo, moved ahead (asked for: a link in the README): a Rust/WebAssembly site (`site/`, after X_eTaL-libraries' site) with every library's demos runnable and editable in the browser on the bundled X_eTaL, its reference, source and types; the footer as the other live demos'; `just pages`, `serve` (port 8487), `publish` (the `gh-pages` branch). |
| 9 | explorer-cli (done) | `libs/Explorer`: the Classical FBP Explorer (p. 71), Generate -> Transform -> Filter -> Collect with four rates and three capacities as parameters (`ex:e_xplore`), the occupancy per tick as a table and a chart (`[]S_HOW`), the scheduling trace, a summary; the acceptance as tests (deterministic, a rate or a capacity changing the trace as expected); the live demo leads with it. Found and fixed: the Scheduler called a run stuck on a tick where a component with a rate below one idled building credit; such a tick is now traced `sc:Waited` and is not stuck. |
| 10 | xetal-bump-bcdd353 (done) | The X_eTaL pin moved to bcdd353 (ask X2 landed); done in another session. |
| 11 | network-dsl (done) | `nw:n_etwork<` in `libs/Networks/src/Networks.xtlm`: process lines (`name: INS -> OUTS`, `?` optional) and connection lines (`a.OUT -> b.IN [64]`, `[64 dropOldest]`) in a raw string, `;` or newlines between, `#` comments; the macro builds the network with `nw:p_rocess` and `nw:c_onnect` while the program is compiled and writes the tables, so their refusals (and its own: no capacity, a bad line, name or policy) stop the compiler at the text, naming the line. The p. 52 network in the notation matches the function-built one table for table; each refusal and every expansion pinned. |
| 12 | interface (done) | `docs/interface.md`: what a repository building on this one may rely on (stable, changing, internal), library by library, the component contract and a run; how changes are announced (a CHANGES.md line starting "Interface change:", the list in that document, listed in docs/interface.md's ledger for X_eTaL-microservices to read); X_eTaL-microservices' asks of this repository answered one by one, the open ones placed in Sagas 2 and 4. Saga 1 closed. |

### Saga 2 -- structure (active)

Starts after step 12 (the interface) closes Saga 1. Each step
is a library change or a new library with its tests, a demo and its
page on the live demo; the gate, docs, commit, push and report as in
Saga 1.

| # | Step | What |
| - | ---- | ---- |
| 1 | substreams (done) | Kinds declared with Tags per F13 (Packets' `ip:Data`, `ip:Open`, `ip:Close` from `@ tg:e_num< "Kind: data open close"`, its name table replacing `h:k_indName`; a breaking change to Packets' exports, recorded in CHANGES.md and listed in docs/interface.md's ledger for X_eTaL-microservices to read). Bracket IPs through components: `co:g_roup` (every n payloads, or by a key, between an open and a close bracket), `co:u_ngroup`, `co:c_ollate` (merge sorted streams on a key, brackets at each change of key, Morrison's Collate); brackets pass through transform, filter and copy untouched; the Packets audit covers them. Needs payload kinds through the Scheduler (an IP's kind, not only its payload, reaching a component). |
| 2 | composites (done) | Composite components: a subnetwork with exported ports (`nw:c_omposite`), flattened into the enclosing network before it runs (names qualified, `outer.inner`); a composite inside a composite; the flattened tables validated as any network. |
| 3 | feedback (done) | Cyclic networks run: a loop whose IPs go round until a condition holds (a counter, a retry), the p. 52 network with its feedback paths run end to end; how a loop ends (end of stream through a cycle) decided and documented. |
| 4 | selective-receipt (done) | A process choosing which input port to read this tick (the step function says which ports it will take from, the others wait), and control IPs on a `CTRL` port (p. 40) taking effect before data. |
| 5 | records (done) | The standard record (F17): an envelope naming the body's schema, a body of Int, Float and text fields (scalars or arrays); schemas as a table; pack and unpack to a user's tuple by a macro from the schema's text; Packets, the Scheduler and Components generic in the payload type, a run of Floats unchanged; a stream of one schema; schemas named by a macro, a misfit refused when the program is compiled where the schemas are known (by the macro, or as a type error), else before the run, a wrong record at run time `error[bad-schema]`; an interface change. |
| 6 | pipes | A new library, Pipes (`pi:`): CMS Pipelines over X_eTaL records. Stages are X_eTaL functions on records (filter, locate, change, take, drop, count, sort, spec, duplicate, join); pipelines are composed by functions and by a macro, `pi:p_ipe<` (`PIPE ... \| stage \| ... ?`, labels for several streams, X_eTaL lambdas inline), checked when the program is compiled, schemas too (a stage that cannot take the schema before it is refused there, naming the stage), expanded to an FBP network the Scheduler runs. A demo on employee records and a page on the live demo. |
| 7 | deadlock | Deadlock analysis: from a stuck run, the wait-for graph (who waits for whom, through which full or empty connection) and its cycle; from the tables alone, the static risks (a loop of bounded connections, a merge feeding back), as a report and a drawing. |
| 8 | array-ports | Array ports (`OUT[0..n]`): indexed ports in the notation and the tables; copy and router over an array port; load balancing across n workers as a demo. |
| 9 | packet-metadata | X_eTaL-microservices' ask: envelope fields beside the payload (trace id, class, deadline, idempotency key) as more columns of the packet table (F13); the Scheduler carries them from the IPs a component takes to those it sends unless the component says otherwise. |
| 10 | port-contracts | X_eTaL-microservices' ask: a contract per port (a payload kind or a contract name) as a column of the ports table, in the notation (`IN:order`), checked across each connection by validation. |

Decided for this saga (2026-12-01): substreams use Int kinds (F13),
not waiting for X1, which was declined. Step 1 decided how kinds reach a
component (F14: stream steps, plain ones wrapped by `sc:p_lain`). Done
in step 1: Packets' kinds from `tg:e_num<` (`ip:Kinds` the names,
`ip:s_how` a stream as text, `error[bad-kind]` checked in
`ip:c_reate`); the Scheduler's stream steps; Components' `co:g_roup`,
`co:g_roupBy`, `co:u_ngroup`, `co:c_ollate`, `co:k_eep`; a Collate
demo. Not done there: a group closes when the next group's first
payload arrives or the input ends, not at its n-th payload. Composites (step 2) are flattened by
a function, `nw:f_latten`, not the notation's macro: an instance is an
ordinary process line, so the notation needs nothing new, and the
network stays the three tables. Steps for a flattened network are
given in its process order, by hand. Selective receipt (step 4, F16)
pairs a step with a selector; Components' `co:g_ate` (a valve worked by
CTRL) and `co:a_lternate` (ports read strictly in turn) use it, with a
valve demo. Records and Pipes (steps 5 and 6, F17) were added on
2026-12-05, ahead of deadlock, since every later step builds on what a
payload is. Done in step 5: the Records library (`rc:`, the record,
schemas read at run time or by the macro `rc:s_chema<` with pack and
unpack, a function on records for components); Packets, the Scheduler
(`sc:s_tartWith`) and the Components without arithmetic on their state
generic in the payload; `co:s_upply`; a payroll demo. Stages declaring
the schemas they take and send move to step 6, where stages are
composed: until then a misfit is a type error or `error[bad-schema]`.
### Saga 3 -- the explorer in the browser (planned)

The live site exists from step 8 (every library's demos run in the
browser). This saga makes the Classical FBP Explorer a live page on it, following X_eTaL-games' and
X_eTaL-libraries' page patterns (the page shows only what X_eTaL prints
or draws): stepping, packet inspection, capacity and rate controls.

### Saga 4 -- beyond simulation (planned)

A pattern catalog as data (Morrison's concepts and his 2005 patterns,
with status, tests and demos), checkpointing, performance (batching,
capacities), an asynchronous runtime through X_eTaL-extensions, and
what X_eTaL-microservices asked for beyond Saga 2 (docs/interface.md):
a hook per delivery (a tap) for wire taps, journals and fault
injection, and a transport column on connections (local, then remote)
that leaves components unchanged. Deployment boundaries stay there.

## When X_eTaL-microservices can build on this

It can now: Saga 1 is done, and `docs/interface.md` is the interface
to target (components, IPs, ports, connections, networks and their
notation, a run and its trace), marked stable, changing or internal.
Interface changes are announced as that document says. X_eTaL-
microservices pins `e52c497` (2026-11-29), before Explorer, the
notation and the interface document; it moves its pin only with its owner's agreement, between its steps, after reading the ledger in docs/interface.md. This repository never edits it.

## Open questions

- Payload types: numbers (Floats), with kinds as Int codes (F13); ask
  X1 was declined, so this is the design, not an interim. Boxed text
  as a payload column beside the numbers is still open.
- Time: rates in IPs per second with a fixed tick of one second
  (taken as the default at step 3: within a second producer and
  consumer work concurrently, so a consumer takes what arrives that
  second, which reproduces the p. 47 numbers exactly).
- Library names and aliases: `Connections` (`cn:`), `Packets` (`ip:`),
  `Networks` (`nw:`), `Scheduler` (`sc:`), `Components` (`co:`) are
  proposed; none collides with X_eTaL's standard libraries or
  X_eTaL-libraries'.
- The local port for this repository's pages: 8487 (unused by the
  other X_eTaL repositories) is proposed.
