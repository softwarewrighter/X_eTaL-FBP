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
| `co:s_upply rate` | OUT | a source sending the payloads its state holds (its initial state is what it sends), at most `rate` a tick (a whole number), never more than there is room for; then finishes. Payloads of any type: Floats, or records (`error[bad-rate]` below 1) |
| `(steps, z) co:f_reshOf` | | an empty state of z's type for each step (z a column of payloads, `rc:n_one @` for records), for `sc:s_tartWith` |

## Payloads of any type

Supply, filter, transform, copy, merge, router and collect do no
arithmetic on their state, so they take payloads of any type: records
of the Records library (an envelope naming a schema, a body of Int,
Float and text fields) run through them on the Scheduler's
`sc:s_tartWith`, a function on records written with `rc:p_er` (for
filter and router) or `rc:l_ift` (for transform). The others keep
numbers in their state (generate's count, throttle's credit, a gate's
setting, the substream components' groups) and take Floats.

## Substreams

These are stream steps (the Scheduler's `sc:s_tartStreams`): they see
each IP's kind and send kinds, so they make, read and remove the open
and close brackets around substreams (the Packets library's). A
bracket's payload names its substream: a group's number or key.

| Component | Ports | What |
| --------- | ----- | ---- |
| `co:g_roup n` | IN, OUT | every `n` payloads between an open and a close bracket, the brackets carrying the group's number (1, 2, ...); the last group may be short (`error[bad-size]` below 1) |
| `co:g_roupBy f` | IN, OUT | each run of payloads with one key (`f` answers a key for each payload) between brackets carrying the key; payloads sorted on the key make one group per key (`error[bad-function]` for the wrong number of keys) |
| `co:u_ngroup @` | IN, OUT | the data passed on, the brackets dropped: one stream again |
| `co:c_ollate f` | IN..., OUT | Morrison's Collate: the sorted streams on its input ports merged into one on the key `f` answers, lowest key first (the first port's on a tie), a substream per key; it waits until every unfinished port has a payload waiting; brackets arriving are dropped (`error[bad-function]` for the wrong number of keys) |
| `co:k_eep @` | IN | a sink keeping every IP, kind and payload, brackets included |
| `co:k_ept state` | | what a `co:k_eep` process kept, `(kinds, payloads)`, for `ip:s_how` |

The other components are plain. In a run of stream steps wrap each in
`sc:p_lain`: brackets then pass around it untouched, so a transform,
filter or copy leaves substreams as they are (a copy sends them on
every port), and a plain sink such as `co:c_ollect` keeps only the
data.

```
fs := (e_nclose sc:p_lain co:g_enerate (1.0, 1.0, 7, 2.0)) c_at (e_nclose co:g_roup 3) c_at (e_nclose sc:p_lain co:t_ransform '{ v -> v * v }) c_at e_nclose co:k_eep @
r := 100 sc:r_un sc:s_tartStreams (n, fs, co:f_resh fs)
```

A group sends its close bracket when the next group's first payload
arrives, or when its input ends. Data of a new key makes a close, an
open and the payload at once: the first is always taken when there is
any room, and what does not fit the Scheduler holds, the process
blocked, so groups pass through connections of capacity 1. A bracket
arriving at a group closes the group it has open and passes on, so
substreams stay nested.

Several connections into one input port are already merged by the
Scheduler, in the order they were made; `co:m_erge` merges several
ports, and fairly.

## Selective receipt

These choose which input ports they read each tick, and the others
wait. Each answers a `(selector, stream step)` pair for the
Scheduler's `sc:s_tartSelective`: the selector says, from the
process's state, which ports it reads next. Any other component is
made such a pair, reading every port, by `sc:e_very` (a plain one by
`sc:e_very sc:p_lain`).

| Component | Ports | What |
| --------- | ----- | ---- |
| `co:g_ate open` | IN, CTRL, OUT | a valve: while open it passes on what waits on IN (any kind, as much as there is room for); while shut it reads only CTRL, and what arrives on IN waits, backpressure passing upstream. A data payload on CTRL opens it when not 0.0 and shuts it when 0.0, before the data waiting with it. `open` (1 or 0) is how it starts; once CTRL has closed a shut gate opens, as nothing could shut it again (`error[bad-ports]` for other than two input ports) |
| `co:a_lternate @` | IN..., OUT | one IP from each input port strictly in turn, reading only the port whose turn it is (unlike `co:m_erge`, which takes what is there); a closed, empty port loses its turn; IPs of any kind, one a tick |

```
fs := (e_nclose sc:e_very sc:p_lain co:g_enerate (1.0, 1.0, 16, 2.0)) c_at (e_nclose sc:e_very sc:p_lain co:g_enerate (0.0, 1.0, 2, 0.34)) c_at (e_nclose co:g_ate 1) c_at e_nclose sc:e_very sc:p_lain co:c_ollect @
r := 30 sc:r_un sc:s_tartSelective (n, fs, co:f_resh fs)
```

A batch is one payload (a number) because payloads are numbers
(docs/plan.md, F13); a batch carried as a substream is `co:g_roup`.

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

From `../tests/substreams.xtl`, 1 to 7 grouped in threes, squared
and the odd kept by plain components, the brackets passing around
them; and two sorted streams collated on their tens:

```
      5 u:s_een gr
(1.0: 1.0 9.0) (2.0: 25.0) (3.0: 49.0)
      4 u:s_een cr
(1.0: 10.0 15.0 12.0) (2.0: 20.0 25.0 22.0) (3.0: 30.0 35.0 32.0) (4.0: 42.0)
```

From `../tests/networks.xtl`, generate -> transform -> filter ->
collect, the odd triples of 1 to 10:

```
      sc:s_tatus pr
finished at tick 5
      4 u:k_ept pr
3.0 9.0 15.0 21.0 27.0
```

From `../tests/selective.xtl`, a fast stream (three a tick) and a
slow one (one every other tick) read in turn:

```
      4 u:k_ept ar
1.0 101.0 2.0 102.0 3.0 4.0
```

From `../tests/records.xtl`, employees routed by department, sales
raised, merged, copied, and one copy changed into pay records:

```
      _ := '{ b -> p_rint! pay rc:s_how d_isclose b } m_ap paid
SMITH 4250.0
JONES 6250.0
DOE 5083.333333333333
ROE 6666.666666666667
```

## Demos

- [`demos/pipeline.xtl`](../demos/pipeline.xtl): Generate -> Throttle
  -> Transform -> Filter -> Collect. The source offers 4 a tick and
  the throttle passes 2, so the connection between them fills and the
  source is held to the throttle's pace. It shows the events tick by
  tick, the payloads collected, the audit and the occupancy, drawn.
- [`demos/collate.xtl`](../demos/collate.xtl): Morrison's Collate.
  Two sorted streams of amounts merged with a substream per account,
  a fee taken by a plain transform the brackets pass around, and the
  totals per account read from the substreams.
- [`demos/valve.xtl`](../demos/valve.xtl): selective receipt. A gate
  shut by its controller at tick 3 and opened at tick 6: while shut it
  reads only CTRL, the readings wait and their connection fills, the
  occupancy drawn; then two streams of different rates read strictly
  in turn by alternate.

## Provenance

Written for X_eTaL-FBP, after J. Paul Morrison's *Flow-Based
Programming* (1994 and 2010), whose standard components (generators,
filters, collators, copiers, splitters, and the grouping of IPs into
substreams by brackets) these follow, with selective receipt (a
process receiving from the port it names) and a CTRL port taking
effect before data (the research's p. 40), and the
research's Classical FBP Explorer (Generate -> Transform -> Filter ->
Collect).
