# CHAOS_POISON_EVERY/CHAOS_POISON: poison-job test (crash kills the executing process; raise throws) (oban: the whole BEAM VM halts with 137)
# queue-chaos adapter for Oban (OSS, Postgres). Protocol: see ../../README.md.
# CHAOS_STUCK_MS -> Oban.Plugins.Lifeline rescue_after (re-runs jobs left `executing` by a dead node);
# Lifeline interval = 1 s so rescue timing is set by rescue_after, not the plugin's 1 min default.
# Only other non-default: backoff 1 s so retries drain. SIGTERM: the BEAM stops applications (init:stop);
# Oban waits up to shutdown_grace_period = CHAOS_GRACE_MS for running jobs. Jobs still running are
# left `executing` (OSS) and rescued by Lifeline later. Job processes killed at the deadline log nothing.
defmodule ObanChaos.Repo do
  use Ecto.Repo, otp_app: :oban_chaos, adapter: Ecto.Adapters.Postgres
end

defmodule ObanChaos.Migration do
  use Ecto.Migration
  def up, do: Oban.Migration.up()
  def down, do: Oban.Migration.down()
end

defmodule ObanChaos.Job do
  use Oban.Worker, queue: :chaos, max_attempts: 25

  @impl true
  def backoff(_job), do: 1

  @impl true
  def perform(%Oban.Job{args: %{"id" => id, "ms" => ms}} = job) do
    ObanChaos.emit("START", id)
    ObanChaos.trace("START_ROW #{id} oban_id=#{job.id} attempt=#{job.attempt} attempted_at=#{job.attempted_at} by=#{inspect(job.attempted_by)}")
    pe = String.to_integer(System.get_env("CHAOS_POISON_EVERY") || "0")

    if pe > 1 and rem(id, pe) == pe - 2 do
      if System.get_env("CHAOS_POISON") == "crash", do: System.halt(137)
      raise "poison job"
    end

    Process.sleep(ms)
    ObanChaos.emit("END", id)
    :ok
  end
end

defmodule ObanChaos.Application do
  # Repo and Oban live under this app's supervisor so SIGTERM (init:stop) stops them in order and
  # Oban gets its shutdown_grace_period (started outside a supervision tree it would just be killed).
  use Application

  def start(_type, _args) do
    Application.put_env(:oban_chaos, ObanChaos.Repo, url: System.fetch_env!("CHAOS_URL"), pool_size: 10, log: false)
    {:ok, sup} = Supervisor.start_link([ObanChaos.Repo], strategy: :one_for_one, name: ObanChaos.Sup)
    ObanChaos.attach_debug()
    ObanChaos.migrate(0)
    {:ok, _} = Supervisor.start_child(sup, {Oban, ObanChaos.oban_opts(Application.get_env(:oban_chaos, :role))})
    {:ok, sup}
  end
end

defmodule ObanChaos do
  def emit(kind, id) do
    line = "#{kind} #{id} #{System.get_env("CHAOS_WORKER_ID", "")} #{System.os_time(:millisecond)}\n"
    # write straight to fd 1 (no group-leader buffering) so a SIGKILL right after END keeps the line
    # the port is opened by the long-lived main process (a port closes when its owner exits)
    Port.command(:persistent_term.get(:chaos_out), line)
  end

  # CHAOS_DEBUG=1: triage log on stderr (worker-<id>.stderr); the START/END protocol on stdout is unchanged.
  def trace(msg) do
    if System.get_env("CHAOS_DEBUG") == "1",
      do: IO.binwrite(:standard_error, "DBG #{System.os_time(:millisecond)} #{System.get_env("CHAOS_WORKER_ID", "")} #{msg}\n")
  end

  # rescue/stage results are plain maps (id, queue, state), fetch results are Job structs
  defp ids(jobs) when is_list(jobs),
    do: Enum.map(jobs, fn j -> {get_in(Map.get(j, :args) || %{}, ["id"]), Map.get(j, :id), Map.get(j, :state), Map.get(j, :attempt)} end)
  defp ids(_), do: []

  def attach_debug do
    if System.get_env("CHAOS_DEBUG") == "1" do
      engine = for op <- ~w(complete_job error_job fetch_jobs rescue_jobs stage_jobs snooze_job cancel_job)a,
                   kind <- [:stop, :exception], do: [:oban, :engine, op, kind]
      events = engine ++ [[:oban, :plugin, :stop], [:oban, :plugin, :exception], [:oban, :job, :exception]]
      :telemetry.attach_many("chaos-debug", events, &__MODULE__.on_event/4, nil)
    end
  end

  def on_event([:oban, :engine, op, kind], _m, meta, _) do
    job = meta[:job]
    jid = if job, do: "#{job.args["id"]}/#{job.id} state=#{job.state}", else: ""
    jobs = if op in [:fetch_jobs, :rescue_jobs, :stage_jobs], do: " jobs=#{inspect(ids(meta[:jobs] || meta[:result]))}", else: ""
    err = if kind == :exception, do: " err=#{inspect(meta[:reason]) |> String.slice(0, 200)}", else: ""
    if op not in [:fetch_jobs, :rescue_jobs, :stage_jobs] or jobs != " jobs=[]" or kind == :exception,
      do: trace("ENGINE #{op} #{kind} #{jid}#{jobs}#{err}")
  end

  def on_event([:oban, :plugin, kind], _m, meta, _) do
    if meta[:plugin] == Oban.Plugins.Lifeline do
      r = ids(meta[:rescued_jobs]); d = ids(meta[:discarded_jobs])
      if kind == :exception or r != [] or d != [],
        do: trace("LIFELINE #{kind} rescued=#{inspect(r)} discarded=#{inspect(d)} err=#{inspect(meta[:error])}")
    end
  end

  def on_event([:oban, :job, :exception], _m, meta, _) do
    trace("JOB_EXC #{meta.job.args["id"]}/#{meta.job.id} kind=#{meta[:kind]} state=#{meta[:state]} reason=#{inspect(meta[:reason]) |> String.slice(0, 200)}")
  end

  defp env_int(k, d), do: String.to_integer(System.get_env(k, Integer.to_string(d)))

  def oban_opts("work") do
    [repo: ObanChaos.Repo,
     queues: [chaos: env_int("CHAOS_CONCURRENCY", 4)],
     shutdown_grace_period: env_int("CHAOS_GRACE_MS", 15000),
     plugins: [{Oban.Plugins.Lifeline, rescue_after: env_int("CHAOS_STUCK_MS", 10000), interval: 1000}]]
  end

  def oban_opts(_), do: [repo: ObanChaos.Repo, queues: false, plugins: false]

  # concurrent callers (enqueue + workers) can race on DDL; retry
  def migrate(n) do
    Ecto.Migrator.run(ObanChaos.Repo, [{1, ObanChaos.Migration}], :up, all: true, log: false)
  rescue
    e -> if n < 20, do: (Process.sleep(100 + 50 * n); migrate(n + 1)), else: reraise(e, __STACKTRACE__)
  end

  def main(["enqueue", s, e, ms]) do
    {s, e, ms} = {String.to_integer(s), String.to_integer(e), String.to_integer(ms)}
    s..(e - 1)//1
    |> Enum.map(&ObanChaos.Job.new(%{"id" => &1, "ms" => ms}))
    |> Enum.chunk_every(500)
    |> Enum.each(&Oban.insert_all/1)
  end

  def main(["work", _wid]) do
    # SIGTERM -> System.stop (init:stop) -> applications stop in order; Oban drains within its grace period
    System.trap_signal(:sigterm, fn -> System.stop(); :ok end)
    Process.sleep(:infinity)
  end

  def main(_), do: (IO.puts(:stderr, "usage: adapter enqueue <start> <end> <work_ms> | adapter work <worker_id>"); System.halt(2))
end
