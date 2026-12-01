# Explorer

The Classical FBP Explorer: Generate -> Transform -> Filter -> Collect,
each process at its own rate, each connection with its own capacity,
run by the [Scheduler](../../Scheduler/docs/README.md) on the
[standard components](../../Components/docs/README.md).

```
"ex:" u_se< "Explorer"
```

Put each library's `src/` directory on `XETAL_PATH` (`just eval` and
`just demo` do; see the [README](../../../README.md)); `ex:` is the
recommended alias. It imports Networks, Connections, Scheduler and
Components from this repository, and Plot and Format from
X_eTaL-libraries.

## The network

```
generate.OUT -> transform.IN [c1]
transform.OUT -> filter.IN [c2]
filter.OUT -> collect.IN [c3]
```

- `generate` sends the payloads 1.0, 2.0, ..., `count` of them, at
  most its rate a tick and no more than there is room for.
- `transform` squares each payload; `filter` keeps the even squares;
  `collect` keeps what reaches it. Each takes at most its rate a tick
  (the rest waits in the connection); a rate below one carries its
  fraction over, so 0.5 takes one every other tick (the trace shows
  the ticks between as `waited, pacing itself`).
- Every connection blocks when full (backpressure): a slow process
  fills the connection in front of it, then the one before that, back
  to `generate`, which is held to its pace.

The parameters are a count, four rates (Floats, a tick: generate,
transform, filter, collect) and three capacities (Ints, in network
order).

## Functions

| Function | What |
| -------- | ---- |
| `ex:e_xplore (count, rates, caps)` | the explorer run until it finishes (at most 1000 ticks): a Scheduler run, read with `sc:` as well as below. Four rates, each above 0 (`error[bad-rate]`); three capacities (`error[bad-capacity]`, and below 1 refused by Networks); a count of 0 or more (`error[bad-count]`) |
| `ex:n_etwork caps` | the network, its three capacities caps |
| `ex:c_omponents (count, rates)` | the four step functions, boxed, in network order |
| `ex:Names` | the process names, in network order |
| `ex:t_able r` | the occupancy of each connection at the end of each tick, a row per tick |
| `ex:s_ummary r` | the status, what was collected, when each process finished, each connection's peak occupancy and how many ticks it ended full |
| `ex:d_raw! r` | the occupancy of each connection per tick as a chart, a line each (`[]S_HOW`) |
| `ex:c_ollected r` | the payloads collect kept, in order |
| `ex:f_inishedAt r` | the tick each process finished at (0 if it did not) |
| `ex:p_eak r`, `ex:f_ull r` | each connection's highest occupancy at the end of a tick; how many ticks it ended full |
| `ex:c_apacities r` | each connection's capacity |

## Examples

From `../demos/explorer.xtl`: collect takes one every other tick, the
others four a tick, every connection holds three:

```
      r := ex:e_xplore (16, 4.0 4.0 4.0 0.5, 3 3 3)
      ex:t_able r
tick  generate -> transform [3]  transform -> filter [3]  filter -> collect [3]
----  -------------------------  -----------------------  ---------------------
   1                          0                        0                      1
   2                          0                        0                      2
   3                          0                        0                      3
   4                          0                        3                      2
   5                          3                        1                      3
   ...
  16                          0                        0                      0
      ex:s_ummary r
finished at tick 16
collected 8: 4.0 16.0 36.0 64.0 100.0 144.0 196.0 256.0
generate finished at tick 7
transform finished at tick 8
filter finished at tick 11
collect finished at tick 16
generate -> transform [3]: peak 3, full for 1 of 16 ticks
transform -> filter [3]: peak 3, full for 3 of 16 ticks
filter -> collect [3]: peak 3, full for 5 of 16 ticks
```

What changing a parameter does (`../tests/acceptance.xtl`):

- A capacity of 12 in front of collect: the backlog waits there (peak
  5), generate, transform and filter finish at tick 6, but the run
  still takes 16 ticks: capacity absorbs a mismatch of rates, it does
  not remove it.
- Collect at 2 a tick: nothing waits at the end of a tick; done by
  tick 6.
- Transform at 0.5: its input fills, its outputs never do; 32 ticks.
- The same parameters give the same trace and occupancy, every run.

## Demos

- [`demos/explorer.xtl`](../demos/explorer.xtl): the network, the
  scheduling trace, the occupancy table and chart and the summary of
  a run with a slow collect, then the same with a bigger connection
  and with a faster collect.

## Provenance

Written for X_eTaL-FBP, after the Classical FBP Explorer proposed in
the research (`docs/research.pdf`, p. 71).
