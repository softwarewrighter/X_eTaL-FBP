# Components

The standard components of classical FBP, for the Scheduler: each
export takes the component's parameters (numbers, a function) and
answers a step function of the Scheduler's one type,

```
(state, ins, closed, room) -> (state, used, outs, finished)
```

with the parameters held in it. Every process therefore starts from an
empty state (`co:f_resh`).

```
"co:" u_se< "Components"
```

Put each library's `src/` directory on `XETAL_PATH`, and
X_eTaL-libraries' too (`scripts/xt` does both; see the
[README](../../../README.md)); `co:` is the recommended alias.

## Running components

```
fs := (e_nclose co:g_enerate (1.0, 1.0, 10, 3.0)) c_at (e_nclose co:t_ransform '{ v -> 3.0 * v }) c_at e_nclose co:c_ollect @
r := 100 sc:r_un sc:s_tart (n, fs, co:f_resh fs)
```

A function given to a component takes a vector of payloads (Floats)
and answers for each of them at once, as array functions do.

How the components behave together:

- **Backpressure.** Each takes only what it can send now (the room
  its output ports have), so a full connection downstream holds
  everything upstream back, through any number of components.
- **Ports.** A component never names its neighbors. Copy and router
  send on as many output ports as the process has, and merge reads
  as many input ports as it has: the network decides.
- **End of stream.** A component with inputs finishes when they are
  all closed and it has passed on everything; a source finishes when
  it has sent its count.

## Components

| Component | Ports | What |
| --------- | ----- | ---- |
| `co:g_enerate (start, step, count, rate)` | OUT | a source: count payloads `start, start + step, ...`, at most `rate` a tick (a Float: 0.5 sends one every other tick), never more than there is room for; then finishes (`error[bad-count]` below 0, `error[bad-rate]` not above 0) |
| `co:c_ollect @` | IN | a sink: keeps every payload it takes in its state, in order (`sc:s_tates`) |
| `co:t_ransform f` | IN, OUT | each payload replaced by `f`'s answer for it (`error[bad-function]` when `f` answers another number of payloads) |
| `co:f_ilter p` | IN, OUT | passes the payloads `p` answers 1 for, discards the rest (`error[bad-function]` for the wrong number of answers) |
| `co:t_hrottle rate` | IN, OUT | passes payloads unchanged, at most `rate` a tick (a Float; `error[bad-rate]` not above 0) |
| `co:b_atch (size, f)` | IN, OUT | every `size` payloads made into one, `f`'s answer for them (`'{ v -> '+ r_/ v }` sums); an unfinished batch is held in the state, and when the input closes what is left makes a last, shorter batch (`error[bad-size]` below 1) |
| `co:c_opy @` | IN, OUT... | every payload sent on every output port, as many at once as the fullest port has room for |
| `co:m_erge @` | IN..., OUT | the payloads waiting on every input port sent on one output, fairly: one from each port in turn |
| `co:r_outer f` | IN, OUT... | each payload sent on the output port `f` numbers for it (1 the process's first output port); taken in order while their ports have room (`error[bad-route]` for a port out of range, `error[bad-function]` for the wrong number of answers) |
| `co:f_resh steps` | | an empty initial state for each step function, for `sc:s_tart` |

Several connections into one input port are already merged by the
Scheduler, in the order they were made; `co:m_erge` merges several
ports, and fairly.

A batch is one payload (a number) because payloads are numbers until
X_eTaL has algebraic data (docs/xetal-asks.md, X1); a batch carried
as a bracketed substream (the Packets library's brackets) comes when
the Scheduler sends bracket IPs.

The inferred types are pinned in `../tests/types.out`. Where they show
`Never`, that is an X_eTaL inference bug (docs/xetal-asks.md, X3).

**Workaround (X4).** In a lambda given to a component, a function of
type `Num a => a -> Int` (`f_loor`, `c_eiling`) fixes its argument to
Int, so the component then refuses Float payloads. This is an X_eTaL
bug (docs/xetal-asks.md, X4). Write `f_loor 0.0 + v`, not `f_loor v`:

```
co:f_ilter '{ v -> 0 = (f_loor 0.0 + v) m_od 2 }
```

## Examples

From `../tests/alone.xtl`, a router sending odd payloads to port 1
and even ones to port 2, where port 2 has room for one:

```
      r := co:r_outer '{ v -> 2 - (f_loor 0.0 + v) m_od 2 }
      (_, ru, ro, _) := (r)_ (none, e_nclose 1.0 2.0 3.0 4.0 5.0, open, 9 1)
      d_isclose 1 s_elect ro
1.0 3.0
      d_isclose 2 s_elect ro
2.0
```

From `../tests/networks.xtl`, generate -> transform -> filter ->
collect, the odd triples of 1 to 10:

```
      sc:s_tatus pr
finished at tick 5
      4 u:k_ept pr
3.0 9.0 15.0 21.0 27.0
```

## Demos

- [`demos/pipeline.xtl`](../demos/pipeline.xtl): Generate -> Throttle
  -> Transform -> Filter -> Collect. The source offers 4 a tick and
  the throttle passes 2, so the connection between them fills and the
  source is held to the throttle's pace. It shows the events tick by
  tick, the payloads collected, the audit and the occupancy, drawn.

## Provenance

Written for X_eTaL-FBP, after J. Paul Morrison's *Flow-Based
Programming* (1994 and 2010), whose standard components (generators,
filters, collators, copiers, splitters) these follow, and the
research's Classical FBP Explorer (Generate -> Transform -> Filter ->
Collect).
