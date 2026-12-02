# Networks

FBP networks as data: processes with named input and output ports,
and the bounded connections between them, as tables; checked while
they are built, then validated (every required port connected) and
analyzed (adjacency, feedback loops, sources, sinks, reachability).
Or written as text, `gateway.OUT -> validate.IN [64]`, read by the
macro `nw:n_etwork<` when the program is compiled, a misspelled
process or port refused there. Composite components, subnetworks
with exported ports, are flattened into a network before it runs.

```
"nw:" u_se< "Networks"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Networks.xtl`, and its macro, `Networks.xtlm` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples |
| [`demos/`](demos/) | the order-processing network, analyzed, and written in the notation; composites, flattened and run |
| [`tests/`](tests/) | reg-rs baselines: the test programs, the notation and what it refuses (`expand-*.rgt` pin the expansions), the pinned export types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo Networks order   # run a demo (or notation, composites)
just run Networks          # run its test programs
just test-lib Networks     # check every baseline
```
