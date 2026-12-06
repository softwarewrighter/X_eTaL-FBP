# Components

The standard FBP components: generate, transform, filter, collect,
copy, merge, router, batch and throttle; for substreams group,
group by key, ungroup and collate; reading ports selectively, gate
(a valve worked by its CTRL port) and alternate; each a step function the
Scheduler runs, made from its parameters, so a network needs no
hand-written step functions. Supply (a source sending what its state
holds), filter, transform, copy, merge, router and collect take
payloads of any type, records of the Records library too.

```
"co:" u_se< "Components"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Components.xtl` |
| [`docs/`](docs/README.md) | the reference: every component, its parameters, examples |
| [`demos/`](demos/) | Generate -> Throttle -> Transform -> Filter -> Collect, run and drawn; Collate, a substream per account; a gate shut and opened by its CTRL port, and alternate |
| [`tests/`](tests/) | reg-rs baselines: each component called alone, each in a network, the refusals, the pinned export types and the demo |

```bash
just demo Components pipeline   # run a demo (or collate, valve)
just run Components             # run its test programs
just test-lib Components        # check every baseline
```
