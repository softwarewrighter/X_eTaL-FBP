# Scheduler

A deterministic FBP scheduler: it runs the processes of a network
(the Networks library), moving information packets (the Packets
library) through bounded connections (the Connections library), tick
by tick.

```
"sc:" u_se< "Scheduler"
```

Put each library's `src/` directory on `XETAL_PATH`, and
X_eTaL-libraries' too (`scripts/xt` does both; see the
[README](../../../README.md)); `sc:` is the recommended alias.

## Components

A component is a pure step function, of one type for every process:

```
(state, ins, closed, room) -> (state, used, outs, finished)
```

| Part | What |
| ---- | ---- |
| `state` | the process's own value (a Float vector for the standard components; in a run of records, a box of records); its initial value holds the component's parameters (as initial information packets would) |
| `ins` | the payloads waiting on each input port, a box per port, in the order the ports were declared (several connections into one port are merged, in the order they were made) |
| `closed` | per input port, 1 when nothing more will arrive on it (every process feeding it has finished and holds nothing) |
| `room` | per output port, how many IPs it can take without blocking (0 when unconnected; plenty when its connection does not block) |
| answer `state` | the new state |
| `used` | per input port, how many IPs it took from the front |
| `outs` | the payloads to send on each output port, a box per port |
| `finished` | 1 when the process has finished |

### Stream steps: kinds and substreams

A plain step sees only payloads. A stream step also sees each IP's
kind (the Packets library's `ip:Data`, `ip:Open`, `ip:Close`), so it
can make, read and remove the brackets around substreams:

```
(state, ins, kinds, closed, room) -> (state, used, outs, kinds, finished)
```

`kinds` is a box per input port beside `ins`, and in the answer a box
per output port beside `outs`, one kind for each payload sent. A kind
is checked where the IP is created: one that is not data, open or
close stops the run with `error[bad-kind]`, and not a kind for each
payload with `error[bad-step]`.

`sc:s_tart` runs plain steps; `sc:s_tartStreams` runs stream steps.
`sc:p_lain step` makes a plain step a stream step, so the two mix in
one run: brackets pass around a plain step untouched. When brackets
lead an input port they are sent on every output port (as many as
there is room for) and the step does not run that tick; otherwise it
runs on the data before each port's first bracket, and what it sends
is data. A plain sink takes the brackets and keeps the data. Its
state is the step's own. `sc:s_tart` wraps every step this way, so a
plain network runs exactly as it did.

### Selective receipt and CTRL

A process may choose which input ports it reads next, the others
waiting (Morrison's receive from a named port). `sc:s_tartSelective`
takes, per process, a pair `(selector, stream step)`, boxed. The
selector, given the process's state, answers a mask of its input
ports in declared order, 1 for each it reads next (a single 1 for
every port); a step chooses what it reads next by what it writes in
its state.

- The process runs when a port it selects has input waiting, or every
  port it selects is closed, or all its inputs are closed.
- The step sees the ports it does not select as empty and open, and
  may take only from those it selects.
- It finishes by the usual rule, all its inputs closed and drained,
  whatever it selects.
- A port named `CTRL` takes effect before data: while IPs wait on it,
  and the process selects it, the process is offered only those. This
  holds for every step, plain ones in a run of `sc:s_tart` too.
- A mask of another length stops the run with `error[bad-step]`.

`sc:e_very step` makes a stream step such a pair, reading every port
(`sc:e_very sc:p_lain step` a plain one); `sc:s_tart` and
`sc:s_tartStreams` make every step one, so their runs are as before.
`sc:s_electing r` gives what each process selects now, and the report
names it: `alt is waiting for input on B`.

### Payloads of any type

The other starts run Float payloads. `sc:s_tartWith` runs payloads of
any one type, given an empty column of it: the Records library's
standard records (`rc:n_one @`), so a network works on X_eTaL data.
Nothing else about a run changes.

## How a run goes

- Each tick every process has one turn, in process order. It first
  delivers any IPs it was left holding; if none remain held, and it
  has input waiting or all its inputs are closed (always, for a
  source), it runs.
- The IPs it takes are discarded; the payloads it sends become new
  IPs, owned by it, then sent into the connection its port feeds.
  Sends are seen by the processes after it in the same tick.
- What a blocking connection cannot take stays with the process,
  which is blocked (does not run) until the connection takes it:
  backpressure. What a dropping connection drops, or a rejecting one
  refuses, is discarded.
- A process whose inputs are all closed and drained finishes; a
  source finishes when it says so.
- A process that runs, takes and sends nothing, but changes its state
  is waiting, pacing itself (a rate below one a tick builds up
  credit): `sc:Waited` is traced, `tick 1: collect waited, pacing
  itself`.
- A run is finished when every process has finished, holding nothing;
  stuck when a tick moves nothing (no IP taken or sent, no process
  finished, none waiting while it paces itself) though it is not
  finished.

### Loops

A network may have feedback loops (the research's p. 52 network has
four): IPs go round until a condition sends them out, a retry or a
counter. A process on a loop is fed by processes it feeds, so its
input ports would never close by the rule above. A loop ends by
quiescence:

- after a tick that moved nothing, while every connection is empty
  and no process holds IPs, an input port fed from the process's own
  loop (the feeding process and it reach each other) counts as
  closed;
- the processes on the loop then finish as any do, and the closing
  spreads around it and on downstream;
- that tick is a grace tick: a run is stuck only if it, too, moves
  nothing. A loop that cannot close (a port fed from outside it by a
  process that never finishes) or a loop of full connections, its
  processes blocked holding IPs, is stuck.

An empty loop with no source finishes at tick 2.

A component that answers the wrong number of counts or outputs, or
takes more IPs than are waiting, stops the run with
`error[bad-step]`.

## Functions

| Function | What |
| -------- | ---- |
| `sc:s_tart (network, steps, states)` | a run at tick 0: a boxed step function and an initial state per process, in process order (`error[bad-components]` for the wrong number) |
| `sc:s_tartStreams (network, steps, states)` | the same, each step a stream step |
| `sc:p_lain step` | a plain step as a stream step, brackets passing around it |
| `sc:s_tartSelective (network, pairs, states)` | the same, each process a `(selector, stream step)` pair choosing the input ports it reads |
| `sc:s_tartWith (network, pairs, states, z)` | the same, for payloads of any type: z a column of the run's payloads (`rc:n_one @` for records, the Records library; only its type counts) |
| `sc:e_very step` | a stream step as a pair reading every input port |
| `sc:s_tep r` | one tick |
| `k sc:r_un r` | ticks until finished or stuck, at most k |
| `sc:f_inished? r`, `sc:s_tuck? r` | whether it is finished; whether the last tick moved nothing |
| `sc:s_tatus r` | `finished at tick 3`, `stuck at tick 1` or `running at tick 8` |
| `sc:r_eport r` | the status, what each unfinished process waits for (blocked holding IPs, taking none of those waiting, without room to send, a source not finished, waiting for input, or for input on the ports it selects), and the full connections |
| `sc:t_ick r` | the last tick run |
| `sc:t_race r` | a row per event: tick, process, event (`sc:Ran`, `sc:Sent`, `sc:Blocked`, `sc:Finished`, `sc:Waited`), count |
| `sc:e_vents r` | the trace as text, `tick 3: producer sent 8` |
| `sc:o_ccupancy r` | a row per tick: each connection's occupancy at its end |
| `sc:s_tates r` | each process's state, boxed |
| `sc:d_one r` | whether each process has finished |
| `sc:h_eld r` | how many IPs each process holds, blocked |
| `sc:s_electing r` | the input ports each process selects now, a mask per process, boxed |
| `sc:q_ueues r` | the connections (Connections values), boxed |
| `sc:p_ackets r` | the IP table (a Packets table) |
| `sc:a_udit r` | the Packets audit of the run: none when every IP is in exactly one place |

The inferred types are pinned in `../tests/types.out`; where they show
`Never` that is an X_eTaL inference bug (docs/xetal-asks.md, X3).

## Examples

From `../tests/pipeline.xtl`, generate -> double -> collect, five IPs
in twos:

```
      r := 20 sc:r_un sc:s_tart (n, fs, ss)
      sc:s_tatus r
finished at tick 3
      d_isclose 3 s_elect sc:s_tates r
2.0 4.0 6.0 8.0 10.0
```

From `../tests/feedback.xtl`, payloads halved round a loop
(join -> check -> again -> join) until below 10:

```
      sc:s_tatus h
finished at tick 8
      5 u:k_ept h
5.0 7.5 6.25 8.75 5.625 6.875
```

From `../tests/stuck.xtl`, two relays feeding each other, ping also
fed by a source that neither sends nor finishes: pong's port closes
when the loop drains, ping's cannot:

```
      _ := 'u:p_rint! m_ap sc:r_eport wr
stuck at tick 4
idle is a source that has not finished
ping is waiting for input
```

From `../tests/streams.xtl`, a stream source sending two substreams
through a plain step doubling the data:

```
      r := 50 sc:r_un sc:s_tartStreams (n, (e_nclose 'tp:b_racketed) c_at (e_nclose sc:p_lain 'tp:d_ouble) c_at e_nclose 'tp:k_eeper, none c_at none c_at none)
      ip:s_how (ks, ps)
2.0 (7.0: 4.0 6.0) (8.0: 8.0) 10.0
```

From `../tests/selective.xtl`, alternate reading A then B, B fed by
a source that neither sends nor finishes:

```
      _ := 'u:p_rint! m_ap sc:r_eport wr
stuck at tick 2
idle is a source that has not finished
alt is waiting for input on B
keep is waiting for input
```

## Demos

- [`demos/blocked.xtl`](../demos/blocked.xtl): a producer offering 12
  IPs a tick into a blocking connection of capacity 16, drained 8 a
  tick: its events tick by tick, blocked and released, the occupancy
  drawn, every IP accounted for.
- [`demos/order.xtl`](../demos/order.xtl): the research's
  order-processing network (p. 52) run end to end, a client sending
  nine orders: rejects fed back to the gateway, failed payments
  compensated (inventory releases the stock), results fed back; the
  loops drain and close, and every process finishes.

## Provenance

Written for X_eTaL-FBP, after J. Paul Morrison's *Flow-Based
Programming* (1994 and 2010): processes that run when they have input,
bounded connections that suspend a sender, termination when inputs
close; for loops, the end of stream by quiescence; selective receipt
and a CTRL port taking effect before data (the research's p. 40). The scheduler is a
deterministic simulation (docs/plan.md, F3):
a run is repeatable, so a run is a test.
