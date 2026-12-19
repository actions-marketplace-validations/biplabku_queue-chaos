------------------------------- MODULE Claim -------------------------------
(* Generic job-queue claim/lease protocol with worker crashes.              *)
(* Bug variant 1 (PLAN.md "Formal section"): non-atomic claim. The worker   *)
(* first pops the job from the ready queue (BRPOP) and only then records    *)
(* its lease (ZADD). A crash between the two steps leaves the job in        *)
(* neither place, so nothing ever re-delivers it.                           *)
(* AtomicClaim = TRUE models the fix (one Lua script does both steps).      *)
(* Scope: no network, no clocks; a lease is reaped only after its owner     *)
(* has crashed (live-lease expiry is bug variant 3, not modelled here).     *)
EXTENDS Naturals, FiniteSets

CONSTANTS NJobs, NWorkers, MaxCrashes, AtomicClaim

Jobs    == 1..NJobs
Workers == 1..NWorkers
None    == 0

VARIABLES
    queue,    \* jobs waiting in the ready queue
    holding,  \* holding[w]: job popped by w but whose lease is not recorded yet
    lease,    \* lease[j]: worker that owns j's lease, or None
    running,  \* running[w]: job w is executing, or None
    done,     \* completed jobs
    alive,    \* alive[w]: worker process is up
    crashes   \* number of crashes so far (bounds the state space)

vars == <<queue, holding, lease, running, done, alive, crashes>>

TypeOK ==
    /\ queue \subseteq Jobs
    /\ holding \in [Workers -> Jobs \cup {None}]
    /\ lease \in [Jobs -> Workers \cup {None}]
    /\ running \in [Workers -> Jobs \cup {None}]
    /\ done \subseteq Jobs
    /\ alive \in [Workers -> BOOLEAN]
    /\ crashes \in 0..MaxCrashes

Init ==
    /\ queue = Jobs
    /\ holding = [w \in Workers |-> None]
    /\ lease = [j \in Jobs |-> None]
    /\ running = [w \in Workers |-> None]
    /\ done = {}
    /\ alive = [w \in Workers |-> TRUE]
    /\ crashes = 0

Idle(w) == alive[w] /\ holding[w] = None /\ running[w] = None

\* Claim, first step. Atomic: pop and lease in one step. Non-atomic: pop only.
Pop(w, j) ==
    /\ Idle(w)
    /\ j \in queue
    /\ queue' = queue \ {j}
    /\ IF AtomicClaim
         THEN /\ lease' = [lease EXCEPT ![j] = w]
              /\ running' = [running EXCEPT ![w] = j]
              /\ UNCHANGED holding
         ELSE /\ holding' = [holding EXCEPT ![w] = j]
              /\ UNCHANGED <<lease, running>>
    /\ UNCHANGED <<done, alive, crashes>>

\* Claim, second step (non-atomic variant only): record the lease.
RecordLease(w) ==
    /\ alive[w]
    /\ holding[w] # None
    /\ lease' = [lease EXCEPT ![holding[w]] = w]
    /\ running' = [running EXCEPT ![w] = holding[w]]
    /\ holding' = [holding EXCEPT ![w] = None]
    /\ UNCHANGED <<queue, done, alive, crashes>>

Complete(w) ==
    /\ alive[w]
    /\ running[w] # None
    /\ done' = done \cup {running[w]}
    /\ lease' = [lease EXCEPT ![running[w]] = None]
    /\ running' = [running EXCEPT ![w] = None]
    /\ UNCHANGED <<queue, holding, alive, crashes>>

\* The process dies: everything it held in memory is gone; its leases stay.
Crash(w) ==
    /\ alive[w]
    /\ crashes < MaxCrashes
    /\ alive' = [alive EXCEPT ![w] = FALSE]
    /\ holding' = [holding EXCEPT ![w] = None]
    /\ running' = [running EXCEPT ![w] = None]
    /\ crashes' = crashes + 1
    /\ UNCHANGED <<queue, lease, done>>

Restart(w) ==
    /\ ~alive[w]
    /\ alive' = [alive EXCEPT ![w] = TRUE]
    /\ UNCHANGED <<queue, holding, lease, running, done, crashes>>

\* Lease expiry / reaper: a lease whose owner is not executing the job (the
\* owner crashed; a restarted worker is a new process) goes back to the queue.
\* Lease and running are always set together, so this never reaps a live job.
Reap(j) ==
    /\ lease[j] # None
    /\ running[lease[j]] # j
    /\ queue' = queue \cup {j}
    /\ lease' = [lease EXCEPT ![j] = None]
    /\ UNCHANGED <<holding, running, done, alive, crashes>>

\* All work is done: the system idles (lets TLC tell this from a real deadlock).
Finished == done = Jobs /\ UNCHANGED vars

Next ==
    \/ \E w \in Workers, j \in Jobs : Pop(w, j)
    \/ \E w \in Workers : RecordLease(w) \/ Complete(w) \/ Crash(w) \/ Restart(w)
    \/ \E j \in Jobs : Reap(j)
    \/ Finished

Fairness ==
    /\ \A w \in Workers : WF_vars(RecordLease(w)) /\ WF_vars(Complete(w)) /\ WF_vars(Restart(w))
    /\ \A w \in Workers : WF_vars(\E j \in Jobs : Pop(w, j))
    /\ \A j \in Jobs : WF_vars(Reap(j))

Spec == Init /\ [][Next]_vars /\ Fairness

\* Safety: every job is somewhere the system can still deliver it from.
\* A job popped by a live worker counts (it will record the lease or finish).
Tracked(j) ==
    \/ j \in queue
    \/ j \in done
    \/ lease[j] # None
    \/ \E w \in Workers : alive[w] /\ holding[w] = j
NoLostJob == \A j \in Jobs : Tracked(j)

\* Liveness: every enqueued job is eventually completed.
AllDone == <>(done = Jobs)
=============================================================================
