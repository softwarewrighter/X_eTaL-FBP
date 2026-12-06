# X_eTaL-FBP

<p align="center">
  <img src="images/xetal-logo-violet.png" alt="X_eTaL: eXperimental Extensible Typed Array Language" width="144">
</p>

<p align="center">
  <b><a href="https://softwarewrighter.github.io/X_eTaL-FBP/">The live demo</a></b>
  -- every library's demos, editable and runnable in your browser (WebAssembly)
</p>

Flow-Based Programming for [X_eTaL](https://github.com/softwarewrighter/X_eTaL),
the eXperimental Extensible Typed Array Language: J. Paul Morrison's
classical FBP written in X_eTaL itself. An application is a network
of independently running processes that pass information packets
(IPs) through bounded connections between named ports; the network is
defined apart from the components it connects, so a component never
names its neighbors, and a full connection holds its producer back
(backpressure).

```
  +-----------+  OUT          bounded connection          IN  +-----------+
  | Process A |---o-->[ 3 | 2 | 1 |   |   ]--(3 of 5)------o-->| Process B |
  | producer  |  ERR                                       CTRL | consumer  |
  +-----------+---o-->[ x |   |   ]------------------------o-->+-----------+
```

The networks run in a deterministic simulator first: every run is
repeatable, so a run is a test and its trace can be replayed.

## Libraries

| Library | Alias | What |
| ------- | ----- | ---- |
| [Connections](libs/Connections/README.md) | `cn:` | bounded connections: a FIFO of IPs with a capacity and an overflow policy (block, drop oldest, drop newest, reject), and the producer-consumer backpressure experiment |
| [Packets](libs/Packets/README.md) | `ip:` | information packets with identity: a table of kind, payload, owner and creation tick; ownership checked on every move; an audit against the connections; bracket IPs for substreams |
| [Networks](libs/Networks/README.md) | `nw:` | networks as data: processes with named ports and bounded connections as tables, checked while built, validated, and analyzed (adjacency, feedback loops, sources, sinks, reachability); or written as text, `gateway.OUT -> validate.IN [64]`, read by the macro `nw:n_etwork<` when the program is compiled; composite components flattened into it |
| [Scheduler](libs/Scheduler/README.md) | `sc:` | runs a network: components as pure step functions, tick by tick, every IP accounted for, every event traced; finished, or stuck with a report |
| [Components](libs/Components/README.md) | `co:` | the standard components: generate, transform, filter, collect, copy, merge, router, batch, throttle, for substreams group, ungroup and collate, and gate and alternate, which read their ports selectively; made from their parameters |
| [Records](libs/Records/README.md) | `rc:` | the standard record, so networks work on X_eTaL data: an envelope naming the body's schema, a body of Int, Float and text fields (scalars or arrays); a schema written as text, read by the macro `rc:s_chema<`, which writes pack and unpack to the record's own tuple |
| [Explorer](libs/Explorer/README.md) | `ex:` | the Classical FBP Explorer: Generate -> Transform -> Filter -> Collect with rates and capacities to vary, its occupancy per tick as a table and a chart, its trace |

```
"nw:" u_se< "Networks"
n := @ nw:n_etwork< r"
  gen: -> OUT
  sink: IN ->
  gen.OUT -> sink.IN [5]        # a misspelled process or port stops the compiler here
"
"cn:" u_se< "Connections"
(c, back) := (cn:n_ew (5, cn:Block)) cn:s_end 1 2 3
cn:d_escribe c                     # 3 of 5 slots occupied
```

## Status

Early. Bounded connections, packets, networks, the scheduler, the
standard components and the first explorer are done: a network of
standard components runs, with backpressure passing upstream through
it, and the explorer shows where IPs wait as rates and capacities
change. A network can be written as text, checked when the program is
compiled. Substreams work: components group IPs between brackets
(every n, or by key), collate sorted streams with a substream per
key, and the plain components pass brackets on untouched. A
composite component, a subnetwork with exported ports, is used as one
process and flattened before the network runs. Feedback loops
run and end when they drain; the research's order-processing network
(p. 52) runs end to end. A process can choose which input ports it
reads next, the others waiting, and control IPs on a CTRL port take
effect before data. Payloads can be X_eTaL data: standard records of
Int, Float and text fields, of variable length, whose schema is
written as text and checked when the program is compiled. The
[live demo](https://softwarewrighter.github.io/X_eTaL-FBP/) runs every
library's demos in the browser. [`docs/plan.md`](docs/plan.md) has the architecture
decisions and the roadmap, [`docs/xetal-asks.md`](docs/xetal-asks.md)
what this repository needs from X_eTaL.

## The Classical FBP Explorer

Generate -> Transform -> Filter -> Collect, each process at its own
rate (IPs a tick), each connection with its own capacity, every
connection blocking when full. Collect taking one every other tick
fills the connections back to generate:

```
"ex:" u_se< "Explorer"
r := ex:e_xplore (16, 4.0 4.0 4.0 0.5, 3 3 3)   # count, rates, capacities
ex:t_able r
```

```
tick  generate -> transform [3]  transform -> filter [3]  filter -> collect [3]
----  -------------------------  -----------------------  ---------------------
   1                          0                        0                      1
   2                          0                        0                      2
   3                          0                        0                      3
   4                          0                        3                      2
   5                          3                        1                      3
   ...
```

`ex:s_ummary r` says when each process finished and how long each
connection was full, `sc:e_vents r` gives the scheduling trace, and
`ex:d_raw! r` draws the occupancy. A capacity of 12 in front of
collect lets everything upstream finish by tick 6, but the run still
takes 16 ticks; collect at 2 a tick finishes by tick 6. Run it with
`just demo Explorer explorer`, or on the live demo, where it is the
first thing offered: change a rate or a capacity and run it again.

## How this fits

| Repository | What |
| ---------- | ---- |
| [X_eTaL](https://github.com/softwarewrighter/X_eTaL) | the language: core, macros, types |
| [X_eTaL-libraries](https://github.com/softwarewrighter/X_eTaL-libraries) | reusable X_eTaL libraries (this repository uses its Check and Graphs) |
| **X_eTaL-FBP** | **flow-based programming: components, ports, connections, networks, scheduling, simulation** |
| X_eTaL-microservices (planned) | services, deployment and operations, built on the networks here |

Dependencies point one way: X_eTaL-microservices may depend on
X_eTaL-FBP, never the other way, and X_eTaL-FBP depends only on
X_eTaL and X_eTaL-libraries.

## Using these libraries from another repository

[`docs/interface.md`](docs/interface.md) says what such a repository
may rely on (what is stable, what will change, how changes are
announced), library by library.

A downstream repository (X_eTaL-microservices, say) uses X_eTaL-FBP
the way this repository uses X_eTaL-libraries: it tracks a known-good
commit of X_eTaL-FBP in a file of its own, clones X_eTaL-FBP at that
commit into a gitignored work directory (see `scripts/libraries.sh`
here for the script), and puts each `libs/<Name>/src` of the clone on
`XETAL_PATH`. Then `"cn:" u_se< "Connections"` imports a library under
an alias of its choice. Use the same X_eTaL commit as this
repository's `XETAL_COMMIT` (or a later one the baselines pass on),
and put X_eTaL-libraries' `libs/<Name>/src` (at this repository's
`LIBRARIES_COMMIT`) on the path as well, after X_eTaL-FBP's: the
libraries here may import them.

## The live demo

<https://softwarewrighter.github.io/X_eTaL-FBP/>: pick a library, press
Run, then Edit the program (change a rate or a capacity and run it
again). Every library here, and every X_eTaL-libraries library, can
be imported there with `u_se<`. Each library's reference, source and
exported types are beside its demos.

```bash
just serve            # the site, rebuilt on change: http://127.0.0.1:8487/
just pages            # build it into pages/ (not tracked)
just serve-pages      # preview pages/ at http://127.0.0.1:8487/X_eTaL-FBP/
just publish          # publish pages/ as the gh-pages branch (the live site)
just test-site        # every demo through the browser's engine, as recorded
```

The site (`site/`, a Rust app in WebAssembly built with
[trunk](https://trunkrs.dev), after X_eTaL-libraries' site) embeds the
libraries at build time and runs programs on the bundled X_eTaL at
`XETAL_COMMIT`. `pages/` is built locally and not tracked (the gate
builds it too): `just publish` pushes it as the only commit of the
`gh-pages` branch, replaced on every publish, which GitHub Pages
serves (Settings, Pages: deploy from the `gh-pages` branch, root). It
refuses uncommitted changes or a stale build, so the site always
matches a commit of `main`.

## Layout

| Path | What |
| ---- | ---- |
| `libs/<Name>/` | one library each: `src/` (the `.xtl`, and a `.xtlm` where a macro earns its place), `tests/` (reg-rs baselines), `docs/README.md` (its reference), `demos/` |
| `docs/` | the plan, the asks for X_eTaL, the archival research (`research.pdf`) |
| `scripts/` | the tasks behind `just` |
| `templates/Library/` | the skeleton `just new-lib` copies |
| `site/` | the live demo (Rust, WebAssembly) |
| `images/` | the logo and favicon |

## Build and test

X_eTaL and X_eTaL-libraries are used at known-good commits
(`XETAL_COMMIT`, `LIBRARIES_COMMIT`): `just xetal` clones X_eTaL into
`work/xetal` and builds `bin/xetal`, `just libraries` clones
X_eTaL-libraries into `work/libraries`. Neither copy is tracked.

```bash
just                 # list the tasks
just xetal           # get and build xetal at XETAL_COMMIT
just eval "'+ r_/ r_ange 10"
just test            # every library's reg-rs baselines
just gate            # the pre-commit gate: tests, spelling, markdown
```

Needs: Rust (cargo), [just](https://github.com/casey/just),
[uv](https://github.com/astral-sh/uv), reg-rs and
sw-markdown-checker; for the live demo,
`rustup target add wasm32-unknown-unknown` and
[trunk](https://trunkrs.dev).

## Copyright

Copyright (c) 2026 Michael A Wright

## License

MIT. See [`LICENSE`](LICENSE) and [`COPYRIGHT`](COPYRIGHT).
