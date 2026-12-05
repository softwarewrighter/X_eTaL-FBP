# Scheduler

A deterministic FBP scheduler: components as pure step functions, run
over a network tick by tick, every IP accounted for and every event
traced; a run ends finished, or stuck with a report of what each
process waits for. Stream steps see each IP's kind, for substreams;
feedback loops end when they drain; a process may choose which input
ports it reads next, and a CTRL port is read before data.

```
"sc:" u_se< "Scheduler"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Scheduler.xtl` |
| [`docs/`](docs/README.md) | the reference: the component contract, every function, examples |
| [`demos/`](demos/) | a producer held to its consumer's pace by backpressure; the research's order-processing network run end to end |
| [`tests/`](tests/) | reg-rs baselines: the test programs (their shared components in `tests/lib/Parts.xtl`), the pinned export types and the demos |

```bash
just demo Scheduler blocked   # run a demo (or order)
just run Scheduler            # run its test programs
just test-lib Scheduler       # check every baseline
```
