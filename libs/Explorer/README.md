# Explorer

The Classical FBP Explorer: Generate -> Transform -> Filter -> Collect,
each process at its own rate, each connection with its own capacity,
run tick by tick. Change a rate or a capacity and see where IPs wait:
the occupancy of every connection per tick as a table and a chart,
the scheduling trace, and a summary of the run.

```
"ex:" u_se< "Explorer"
r := ex:e_xplore (16, 4.0 4.0 4.0 0.5, 3 3 3)
ex:t_able r
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Explorer.xtl` |
| [`docs/`](docs/README.md) | the reference: the network, the parameters, every function |
| [`demos/`](demos/) | the explorer: a slow collect filling the chain, then a capacity and a rate changed |
| [`tests/`](tests/) | reg-rs baselines: the acceptance (deterministic runs, a rate or a capacity changing the trace as expected), the refusals, the pinned export types and the demo |

```bash
just demo Explorer explorer   # run the explorer
just run Explorer             # run its test programs
just test-lib Explorer        # check every baseline
```
