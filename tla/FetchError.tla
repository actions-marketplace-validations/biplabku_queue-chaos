---------------------------- MODULE FetchError ----------------------------
(* Bug variant 2 (PLAN.md "Formal section"): a worker that treats a        *)
(* transient broker error as fatal. apalis-core 1.2.0 moves the worker to  *)
(* State::Dead on any fetch_next or heartbeat error, so a broker restart   *)
(* stops the worker for good unless a supervisor restarts it.              *)
(* DieOnError = TRUE models that; FALSE models retry-and-continue.         *)
(* Supervised = TRUE adds a process supervisor that restarts dead workers. *)
(* Claim is atomic here (bug variant 1 is Claim.tla), so the only open     *)
(* question is liveness: does every job still finish?                      *)
EXTENDS Naturals

CONSTANTS NJobs, NWorkers, MaxBrokerRestarts, DieOnError, Supervised

Jobs    == 1..NJobs
Workers == 1..NWorkers
None    == 0

VARIABLES
    queue,    \* jobs waiting in the ready queue
    lease,    \* lease[j]: worker that owns j's lease, or None
    running,  \* running[w]: job w is executing, or None
    done,     \* completed jobs
    alive,    \* alive[w]: worker is still fetching
    broker,   \* broker is reachable
    restarts  \* broker restarts so far (bounds the state space)

vars == <<queue, lease, running, done, alive, broker, restarts>>

TypeOK ==
    /\ queue \subseteq Jobs
    /\ lease \in [Jobs -> Workers \cup {None}]
    /\ running \in [Workers -> Jobs \cup {None}]
    /\ done \subseteq Jobs
    /\ alive \in [Workers -> BOOLEAN]
    /\ broker \in BOOLEAN
    /\ restarts \in 0..MaxBrokerRestarts

Init ==
    /\ queue = Jobs
    /\ lease = [j \in Jobs |-> None]
    /\ running = [w \in Workers |-> None]
    /\ done = {}
    /\ alive = [w \in Workers |-> TRUE]
    /\ broker = TRUE
    /\ restarts = 0

Idle(w) == alive[w] /\ running[w] = None

\* Atomic claim while the broker is up.
Fetch(w, j) ==
    /\ Idle(w)
    /\ broker
    /\ j \in queue
    /\ queue' = queue \ {j}
    /\ lease' = [lease EXCEPT ![j] = w]
    /\ running' = [running EXCEPT ![w] = j]
    /\ UNCHANGED <<done, alive, broker, restarts>>

\* An idle worker polls while the broker is down and gets a connection error.
FetchError(w) ==
    /\ Idle(w)
    /\ ~broker
    /\ IF DieOnError
         THEN alive' = [alive EXCEPT ![w] = FALSE]
         ELSE UNCHANGED alive
    /\ UNCHANGED <<queue, lease, running, done, broker, restarts>>

\* A busy worker's heartbeat fails while the broker is down. Under DieOnError
\* it stops; its job's lease stays and is reaped later.
HeartbeatError(w) ==
    /\ alive[w]
    /\ running[w] # None
    /\ ~broker
    /\ DieOnError
    /\ alive' = [alive EXCEPT ![w] = FALSE]
    /\ running' = [running EXCEPT ![w] = None]
    /\ UNCHANGED <<queue, lease, done, broker, restarts>>

\* Ack needs the broker.
Complete(w) ==
    /\ alive[w]
    /\ running[w] # None
    /\ broker
    /\ done' = done \cup {running[w]}
    /\ lease' = [lease EXCEPT ![running[w]] = None]
    /\ running' = [running EXCEPT ![w] = None]
    /\ UNCHANGED <<queue, alive, broker, restarts>>

\* A lease whose owner is no longer executing the job goes back to the queue.
Reap(j) ==
    /\ broker
    /\ lease[j] # None
    /\ running[lease[j]] # j
    /\ queue' = queue \cup {j}
    /\ lease' = [lease EXCEPT ![j] = None]
    /\ UNCHANGED <<running, done, alive, broker, restarts>>

BrokerDown ==
    /\ broker
    /\ restarts < MaxBrokerRestarts
    /\ broker' = FALSE
    /\ restarts' = restarts + 1
    /\ UNCHANGED <<queue, lease, running, done, alive>>

BrokerUp ==
    /\ ~broker
    /\ broker' = TRUE
    /\ UNCHANGED <<queue, lease, running, done, alive, restarts>>

\* Process supervisor (systemd Restart=always, Kubernetes, etc.).
Restart(w) ==
    /\ Supervised
    /\ ~alive[w]
    /\ alive' = [alive EXCEPT ![w] = TRUE]
    /\ UNCHANGED <<queue, lease, running, done, broker, restarts>>

\* All work is done: the system idles (lets TLC tell this from a real deadlock).
Finished == done = Jobs /\ UNCHANGED vars

Next ==
    \/ \E w \in Workers, j \in Jobs : Fetch(w, j)
    \/ \E w \in Workers :
          FetchError(w) \/ HeartbeatError(w) \/ Complete(w) \/ Restart(w)
    \/ \E j \in Jobs : Reap(j)
    \/ BrokerDown \/ BrokerUp
    \/ Finished

Fairness ==
    /\ \A w \in Workers : WF_vars(\E j \in Jobs : Fetch(w, j))
    /\ \A w \in Workers : WF_vars(Complete(w)) /\ WF_vars(Restart(w))
    /\ \A j \in Jobs : WF_vars(Reap(j))
    /\ WF_vars(BrokerUp)

Spec == Init /\ [][Next]_vars /\ Fairness

\* Safety (as in Claim.tla): every job is still deliverable from somewhere.
NoLostJob == \A j \in Jobs : j \in queue \/ j \in done \/ lease[j] # None

\* Liveness: every enqueued job is eventually completed.
AllDone == <>(done = Jobs)
=============================================================================
