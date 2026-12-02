# X_eTaL-FBP Saga 2 -- structure

From docs/plan.md (which governs; decisions F1-F13 there). Every step ends with the gate passing, docs updated, a detailed commit to main pushed, agentrail complete, and a report.


Starts after step 12 (the interface) closes Saga 1. Each step
is a library change or a new library with its tests, a demo and its
page on the live demo; the gate, docs, commit, push and report as in
Saga 1.

| # | Step | What |
| - | ---- | ---- |
| 1 | substreams | Kinds declared with Tags per F13 (Packets' `ip:Data`, `ip:Open`, `ip:Close` from `@ tg:e_num< "Kind: data open close"`, its name table replacing `h:k_indName`; a breaking change to Packets' exports, recorded in CHANGES.md and told to X_eTaL-microservices). Bracket IPs through components: `co:g_roup` (every n payloads, or by a key, between an open and a close bracket), `co:u_ngroup`, `co:c_ollate` (merge sorted streams on a key, brackets at each change of key, Morrison's Collate); brackets pass through transform, filter and copy untouched; the Packets audit covers them. Needs payload kinds through the Scheduler (an IP's kind, not only its payload, reaching a component). |
| 2 | composites | Composite components: a subnetwork with exported ports (`nw:c_omposite`), flattened into the enclosing network before it runs (names qualified, `outer.inner`); a composite inside a composite; the flattened tables validated as any network. |
| 3 | feedback | Cyclic networks run: a loop whose IPs go round until a condition holds (a counter, a retry), the p. 52 network with its feedback paths run end to end; how a loop ends (end of stream through a cycle) decided and documented. |
| 4 | selective-receipt | A process choosing which input port to read this tick (the step function says which ports it will take from, the others wait), and control IPs on a `CTRL` port (p. 40) taking effect before data. |
| 5 | deadlock | Deadlock analysis: from a stuck run, the wait-for graph (who waits for whom, through which full or empty connection) and its cycle; from the tables alone, the static risks (a loop of bounded connections, a merge feeding back), as a report and a drawing. |
| 6 | array-ports | Array ports (`OUT[0..n]`): indexed ports in the notation and the tables; copy and router over an array port; load balancing across n workers as a demo. |
| 7 | packet-metadata | X_eTaL-microservices' ask: envelope fields beside the payload (trace id, class, deadline, idempotency key) as more columns of the packet table (F13); the Scheduler carries them from the IPs a component takes to those it sends unless the component says otherwise. |
| 8 | port-contracts | X_eTaL-microservices' ask: a contract per port (a payload kind or a contract name) as a column of the ports table, in the notation (`IN:order`), checked across each connection by validation. |

Decided for this saga (2026-12-01): substreams use Int kinds (F13),
not waiting for X1, which was declined. Open: whether composites are
flattened by a function or by the network notation's macro.

