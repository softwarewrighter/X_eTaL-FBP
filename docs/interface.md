# The interface

What a repository building on X_eTaL-FBP (X_eTaL-microservices first)
may rely on: the names, the shapes of the values they take and give,
and what each promises. Everything else (private `h:` helpers, the
inside of a run, the Explorer) may change without notice.

## Using it

Pin a commit of X_eTaL-FBP, clone it at that commit into a gitignored
work directory, and put each `libs/<Name>/src` on `XETAL_PATH`, with
X_eTaL-libraries' `libs/<Name>/src` after them (at this repository's
`LIBRARIES_COMMIT`; Networks and Explorer import its Strings, Graphs,
Plot and Format). Use X_eTaL at this repository's `XETAL_COMMIT` or a
later commit the baselines pass on. Import under any alias; the ones
below are the recommended ones. Dependencies point one way: nothing
here names a service, a deployment or a host, or depends on a
repository that builds on it.

## Stability

| Mark | Means |
| ---- | ----- |
| stable | changes only with notice (below), and then only to add: a new name, a new optional part |
| changing | will change in a planned step, named here; announced the same way |
| internal | not part of the interface: read through the functions given, never by position |

## Connections (`cn:`): stable

A bounded FIFO with a capacity and an overflow policy.

| Name | Takes and gives |
| ---- | --------------- |
| `cn:Block`, `cn:DropOldest`, `cn:DropNewest`, `cn:Reject` | the policies, the Ints 1 to 4; Block (backpressure) is the default everywhere |
| `cn:n_ew (capacity, policy)` | an empty connection |
| `(c, back) := c cn:s_end ids` | ids offered: the connection after, and what it did not admit (blocked or rejected) |
| `(c, ips) := k cn:r_eceive c` | at most k delivered, oldest first, and the connection without them |
| `cn:c_ontents`, `cn:o_ccupancy`, `cn:r_oom`, `cn:c_apacity`, `cn:p_olicy`, `cn:e_mpty?`, `cn:f_ull?`, `cn:u_tilization`, `cn:d_escribe` | reading one |
| `cn:c_ounts` | admitted, blocked, rejected, dropped, delivered |
| `(rate, take, seconds) cn:r_un c` | the producer-consumer experiment (the research's p. 47) |

The value of a connection is internal: read it with these.

## Packets (`ip:`): stable

Information packets with identity. The packet table is columns, never
a record per IP (docs/plan.md F13): kinds, payloads (Floats), owners,
creation ticks; IP i is row i.

| Name | Takes and gives |
| ---- | --------------- |
| `ip:e_mpty @`, `ip:c_ount` | a table with no IPs; how many |
| `ip:e_mptyOf z`, `(kinds, payloads, owner, tick) ip:m_ake t` | a table whose payloads are of z's type (a box of records, say); IPs made in it, payloads kept as they are |
| `(kinds, payloads, owner, tick) ip:c_reate t` | `(t, ids)`: new IPs, owned by a process |
| `ip:m_ove`, `(ids, owner) ip:d_iscard t`, `ip:a_tConnection c` | ownership moved and checked (an IP is in one place at a time, and is sent or discarded, never lost; a connection is an owner too, its code negated) |
| `ip:k_inds`, `ip:p_ayloads`, `ip:o_wners`, `ip:b_orn`, `ip:o_wnedBy`, `ip:a_live`, `ip:d_escribe` | reading |
| `ip:a_udit` | what is wrong between the table and the connections' contents; none when every IP is accounted for |
| `ip:d_epths`, `ip:b_alanced?`, `ip:g_roups`, `ip:s_how` | substreams: the bracket depth, whether brackets balance, the outermost group of each IP; a stream as text, `1.0 (7.0: 2.0 3.0) 5.0` |
| `ip:Data`, `ip:Open`, `ip:Close`, `ip:Kinds` | the kinds, 1, 2, 3, and their names by code |

Kinds are Int codes: data 1, open bracket 2, close bracket 3, declared
with X_eTaL-libraries' Tags (`@ tg:e_num< "Kind: data open close"`),
so Packets imports Tags (put X_eTaL-libraries' `libs/Tags/src` on
`XETAL_PATH`). A kind is checked once, in `ip:c_reate`
(`error[bad-kind]`). A bracket's payload names its substream. When a
sum-type macro (`tg:s_um<`) is tested and pinned upstream the kinds may
move to it, announced as below.

## Networks (`nw:`): stable

A network is the tuple `(names, ports, connections)`, readable as
tables (the research's port-level multigraph, p. 52):

| Part | Holds |
| ---- | ----- |
| names | the processes' names, boxed; process k is the k-th |
| ports | four columns, a row per port: process, name (boxed), direction (`nw:In` 1, `nw:Out` 2), optional (Bool) |
| connections | an Int matrix, a row per connection: from-process, from-port, to-process, to-port, capacity, policy (1 to 4) |

Building, by functions or by text, gives the same tables:

| Name | Takes and gives |
| ---- | --------------- |
| `nw:e_mpty @` | no processes |
| `(name, ins, outs) nw:p_rocess n` | a process with its ports named by words, `"IN CTRL?"` (`?` optional) |
| `(from, to, capacity, policy) nw:c_onnect n` | a connection, `"a.OUT"` to `"b.IN"`; an output feeds one connection, an input may merge several |
| `@ nw:n_etwork< r"..."` | the network written as text, checked when the program is compiled (below) |
| `nw:p_rocesses`, `nw:p_rocessNumber`, `nw:p_orts`, `nw:p_ortProcesses`, `nw:d_irections`, `nw:o_ptional`, `nw:c_onnections`, `nw:l_isting` | reading |
| `nw:p_roblems` | what keeps it from running: unconnected required ports, isolated processes |
| `nw:a_djacency`, `nw:l_oops`, `nw:a_cyclic?`, `nw:s_ources`, `nw:s_inks`, `nw:r_eachable` | analysis |
| `nw:c_omposite (sub, ins, outs)`, `nw:s_ignature`, `(name, c) nw:i_nstance n`, `comps nw:f_latten n` | composites: a subnetwork exporting ports `NAME=process.PORT`; a process standing for it; flattened into the tables before a run, its processes named `name.inner` in its place |

The notation, a line each (or `;` between), `#` comments:

```
gateway: ERROR RESULT -> OUT                       # process: inputs -> outputs
gateway.OUT -> validate.IN [64]                    # a connection, its capacity
validate.REJECT -> gateway.ERROR [16 dropOldest]   # and a policy, if not block
```

A misspelled process or port, a missing capacity, an output used
twice or a connection the wrong way round stops the compiler at the
text, naming the line. Capacities in the text are numbers; a network
with computed ones is built with the functions.

A composite's flattened processes are named `outer.inner`, and an
endpoint's port is what follows its last dot (`"a.odd.OUT"`); a name
given to `nw:p_rocess` still has no dot. Saga 2 adds array ports; they
add to the tables, they do not change the columns above.

## The Scheduler (`sc:`): stable

### A component

A component is a step function, the same type for every process:

```
(state, ins, closed, room) -> (state, used, outs, finished)
```

| Part | Is |
| ---- | -- |
| state | the process's own value between ticks (the standard components use a Float vector); it starts as given to `sc:s_tart` |
| ins | a box per input port: the payloads waiting there, oldest first |
| closed | per input port, whether everything feeding it has finished |
| room | per output port, how many IPs its connection can take now |
| used | per input port, how many of the waiting it took (from the front) |
| outs | a box per output port: the payloads it sends |
| finished | whether it is done (a source says so; a process whose inputs are closed and drained is finished anyway) |

A component never names its neighbors; how many ports it has is the
network's business. Taking only what it can send passes backpressure
upstream.

A stream step also sees and sends each IP's kind, for substreams:

```
(state, ins, kinds, closed, room) -> (state, used, outs, kinds, finished)
```

kinds is a box per port beside ins and beside outs, one kind per
payload (a code that is not a kind is `error[bad-kind]`, not a kind
for each payload `error[bad-step]`). A plain step needs nothing new:
`sc:s_tart` runs plain steps as before, and in a run of stream steps
`sc:p_lain step` wraps one, the brackets passing around it untouched.

A process may read its input ports selectively: per process a pair
`(selector, stream step)`, the selector answering from the process's
state a mask of the input ports it reads next (1 each; a single 1 for
every port). It runs when a selected port has input or every selected
port is closed; the others look empty and open to it, and wait. A
port named `CTRL` takes effect before data: while IPs wait on it, a
process selecting it is offered only those, whatever kind of step it
is. A mask of another length is `error[bad-step]`.

### A run

| Name | Takes and gives |
| ---- | --------------- |
| `sc:s_tart (network, steps, states)` | a run at tick 0: a boxed step function and an initial state per process, in process order |
| `sc:s_tartStreams (network, steps, states)`, `sc:p_lain step` | the same with stream steps; a plain step as a stream step |
| `sc:s_tartSelective (network, pairs, states)`, `sc:e_very step` | the same with a `(selector, stream step)` pair per process; a stream step as a pair reading every port |
| `sc:s_tartWith (network, pairs, states, z)` | the same for payloads of any one type, z an empty column of it (`rc:n_one @` for records) |
| `sc:s_electing run` | the input ports each process selects now, a mask each, boxed |
| `sc:s_tep run`, `k sc:r_un run` | one tick; ticks until finished or stuck, at most k |
| `sc:f_inished?`, `sc:s_tuck?`, `sc:s_tatus`, `sc:r_eport` | where it stands; what each unfinished process waits for |
| `sc:t_ick`, `sc:t_race`, `sc:e_vents`, `sc:o_ccupancy` | the last tick; the trace (a row per event: tick, process, event, count) and as text; each connection's occupancy at the end of each tick |
| `sc:s_tates`, `sc:d_one`, `sc:h_eld`, `sc:q_ueues`, `sc:p_ackets`, `sc:a_udit` | each process's state, finished, IPs held blocked; the connections; the IP table; its audit |
| `sc:Ran`, `sc:Sent`, `sc:Blocked`, `sc:Finished`, `sc:Waited` | the events, 1 to 5 |

A network may have feedback loops. A loop ends by quiescence: after a
tick that moved nothing, with every connection empty and nothing
held, an input port fed from its process's own loop counts as closed,
and the processes on the loop finish; if that tick moves nothing too,
the run is stuck.

Promised: a run is deterministic, a pure function of the network, the
steps and the states: ticks of virtual time, each process's turn once
a tick in process order, the same inputs giving the same trace. Every
IP is accounted for (`sc:a_udit` is empty). The run value itself is
internal: its layout changes as the Scheduler grows (selective
delivery hooks are planned); read it only
with the functions above.

## Components (`co:`): stable

Each is made from its parameters and answers a step function;
`co:f_resh steps` gives their empty initial states.

| Name | Does |
| ---- | ---- |
| `co:g_enerate (start, step, count, rate)` | a source: count payloads, at most rate a tick (a Float), no more than there is room for |
| `co:c_ollect @` | a sink keeping every payload in its state |
| `co:t_ransform f`, `co:f_ilter p` | a payload each replaced by f's answer; only those p keeps |
| `co:t_hrottle rate` | passed on at most rate a tick |
| `co:b_atch (size, f)` | every size payloads made into one by f, the last batch short |
| `co:c_opy @`, `co:m_erge @`, `co:r_outer f` | onto every output port; from every input port fairly; each to the port f numbers |
| `co:g_roup n`, `co:g_roupBy f`, `co:u_ngroup @` | stream steps: every n payloads, or each run of one key, between brackets carrying the group's number or key; the brackets dropped |
| `co:c_ollate f` | a stream step: sorted streams merged on a key, a substream per key (Morrison's Collate) |
| `co:k_eep @`, `co:k_ept state` | a stream sink keeping kinds and payloads; what it kept, `(kinds, payloads)` |
| `co:s_upply rate`, `(steps, z) co:f_reshOf` | a source sending the payloads its state holds, of any type; empty states of z's type. Supply, filter, transform, copy, merge, router and collect take payloads of any type; the others take Floats |
| `co:g_ate open`, `co:a_lternate @` | selective, each a `(selector, stream step)` pair: a valve on IN worked by CTRL (0.0 shuts, other opens; while shut only CTRL is read); one IP from each input port strictly in turn |

## Records (`rc:`): changing

The standard record (docs/plan.md F17): every payload of a run is of
one type, `(envelope, (lengths, ints, floats, texts))`, the envelope an
Int vector whose first entry is the schema's id, the body's fields
Int, Float or text, scalars or arrays, pooled by base type. Changing:
the envelope gains fields (step 9: trace id, class, deadline,
idempotency key) and schemas become port contracts (step 10), so read
a record only through these functions and pack and unpack.

| Name | Takes and gives |
| ---- | --------------- |
| `@ rc:s_chema< r"employee: name:text salary:int v:floats"` | `(schema, pack, unpack)`, the schema read when the program is compiled (refusals stop the compiler); pack takes the tuple, unpack gives it, each field typed |
| `rc:s_chema text` | the same schema read at run time |
| `rc:n_ame`, `rc:i_d`, `rc:f_ields`, `rc:b_ases`, `rc:a_rrays`, `rc:d_escribe` | reading a schema; `rc:Int`, `rc:Float`, `rc:Text`, `rc:Bases` the base types |
| `rc:s_chemaOf`, `rc:i_s?`, `rc:c_heck`, `rc:i_nts`, `rc:f_loats`, `rc:t_exts`, `rc:s_how`, `rc:e_nvelope`, `rc:b_ody` | reading a record |
| `rc:n_one @`, `rc:p_er`, `rc:l_ift` | no records (a run's empty column); a function on records for filter and router, for transform |

A schema's id is a hash of its text, so it is the same wherever the
schema is read. A record of another schema unpacked is
`error[bad-schema]`.

## Not part of the interface

The Explorer library (a teaching demo; it may change with each page of
the live demo), everything named `h:`, the inside of a run and of a
connection, and the live demo's site.

## How changes are announced

A change to anything marked stable or changing above is:

1. made in a commit of its own whose `CHANGES.md` line starts
   **Interface change:** and says what to do;
2. listed below, newest first, with that commit.

This list is the ledger: a repository building on this one reads it
when it considers moving its pin. Nothing here edits that repository;
its own asks file (X_eTaL-microservices' `docs/xetal-FBP-asks.md`)
and its pin are its own, moved between its steps with its owner's
agreement.

### Interface changes

- PENDING (2026-12-06): records; added, nothing to do. A new library,
  Records (`rc:`, the standard record and its schemas; it imports
  X_eTaL-libraries' Strings and Tags). Packets adds `ip:e_mptyOf`,
  `ip:m_ake`; the Scheduler `sc:s_tartWith`; Components `co:s_upply`,
  `co:f_reshOf`, and filter, transform, copy, merge, router and collect
  now take payloads of any type. A run of Floats is unchanged; the
  inferred types of the generic exports show a type variable where
  they showed Float. A run's layout (internal) now holds an IP table of
  the run's payload type.

- 0f4bf33 (2026-12-05): selective receipt; added, and a change of
  behavior for a process with a port named `CTRL`. The Scheduler adds
  `sc:s_tartSelective`, `sc:e_very`, `sc:s_electing`; Components adds
  `co:g_ate`, `co:a_lternate`. Nothing to do for a component: under
  `sc:s_tart` and `sc:s_tartStreams` every process reads every port as
  before. But while IPs wait on a port named `CTRL`, its process is
  now offered only those, so control is read before data. The report
  says `waiting for input on B` for a process selecting some ports.
  A run's layout (internal) now holds a selector per process.

- 1807aee (2026-12-03): feedback loops run; a change of
  behavior, nothing to do for a component. A drained loop now closes
  and finishes (an empty loop with no source finishes at tick 2, where
  it was stuck at tick 1); a run is called stuck one tick later when a
  drained loop could still close. `sc:r_eport` names an unfinished
  source "a source that has not finished".
- d3f96e1 (2026-12-01): composites; added, nothing to do.
  Networks adds `nw:c_omposite`, `nw:s_ignature`, `nw:i_nstance`,
  `nw:f_latten`. An endpoint `process.PORT` is now split at its last
  dot, so a flattened process's port is named `a.odd.OUT`; an endpoint
  with no dot is still `error[bad-endpoint]`.
- 29998ad (2026-12-01): substreams; added, nothing to do. Packets declares its kinds
  with Tags' `e_num<` (codes and names unchanged; new `ip:Kinds`,
  `ip:s_how`) and so imports X_eTaL-libraries' Tags; `ip:c_reate`
  refuses a kind that is not data, open or close (`error[bad-kind]`).
  The Scheduler adds stream steps (`sc:s_tartStreams`, `sc:p_lain`);
  `sc:s_tart` and the plain contract are unchanged, a plain network
  runs as before. Components adds `co:g_roup`, `co:g_roupBy`,
  `co:u_ngroup`, `co:c_ollate`, `co:k_eep`, `co:k_ept`. A run's
  layout (internal) now holds stream steps.

- 2ec3ece (2026-11-30): the Scheduler event `sc:Waited` (5) added; a
  component pacing itself (a rate below one a tick) is no longer
  called stuck. Nothing to do for a component; a reader of the trace
  meets a new event code.

## X_eTaL-microservices' asks, answered

From its `docs/xetal-FBP-asks.md`:

| Its ask | Here |
| ------- | ---- |
| A first library to pin | landed: Connections, Packets, Networks, Scheduler, Components |
| The network as data, a network written with a macro expanding to the tables | landed: the tables above; `nw:n_etwork<` expands to them |
| A deterministic, seeded scheduler on virtual time | landed: integer ticks, deterministic (nothing random is involved, so there is no seed yet) |
| A hook per delivery (a tap), so a wire tap, a journal and a fault injector are hooks or components | planned: Saga 4 (until then, a copy component on a connection is a tap) |
| Packet metadata beside the payload (trace id, class, deadline, idempotency key), passed on unchanged | planned: Saga 2, as more columns of the packet table (F13), carried by the Scheduler from the IPs a component takes to those it sends |
| Port contracts as data (a payload type or contract name per port) | planned: Saga 2, a contract column in the ports table |
| A connection's placement left open (local or remote) | planned: Saga 4, a transport column in the connections table; components unchanged |
| Typed outcomes on a connection to a remote process | X_eTaL-microservices' own: inside one process only ok occurs; a remote transport reports outcomes as data there |
| Overflow policies as data, the p. 47 numbers as a test | landed: Connections; persist and reroute stay X_eTaL-microservices' |
