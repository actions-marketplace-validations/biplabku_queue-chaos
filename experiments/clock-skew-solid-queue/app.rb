# Minimal solid_queue 1.x app with DEFAULT process_alive_threshold (5 min) and heartbeat (60 s).
# Usage: ruby app.rb setup | enqueue N SECONDS | supervise (env SQ_ROLE=worker|dispatcher) | report
require "rails"; require "active_record/railtie"; require "active_job/railtie"; require "solid_queue"
class SkewApp < Rails::Application
  config.load_defaults 8.1
  config.eager_load = false
  config.logger = Logger.new($stderr, level: :warn)
  config.active_job.queue_adapter = :solid_queue
  config.secret_key_base = "x"
  config.solid_queue.process_alive_threshold = ENV["SQ_ALIVE"].to_i.seconds if ENV["SQ_ALIVE"]
  config.solid_queue.process_heartbeat_interval = ENV["SQ_HB"].to_i.seconds if ENV["SQ_HB"]
end
ENV["DATABASE_URL"] ||= "postgres://postgres:pw@db/sq"
SkewApp.initialize!
ActiveRecord::Base.logger = nil
SolidQueue.logger = Logger.new($stderr, level: :info)
# SQ_DBTIME=1: prototype fix. Heartbeats are written and checked with the database clock, not the host clock.
if ENV["SQ_DBTIME"] == "1"
  module SQDbTime
    def self.now
      v = ActiveRecord::Base.connection.select_value("SELECT (now() AT TIME ZONE 'UTC')")
      v.is_a?(String) ? Time.find_zone("UTC").parse(v) : v
    end
  end
  SolidQueue::Process.class_eval do
    scope :prunable, -> { where(last_heartbeat_at: ..(SQDbTime.now - SolidQueue.process_alive_threshold)) }
    after_create { update_columns(last_heartbeat_at: SQDbTime.now) }
    def heartbeat
      restore_attributes
      with_lock { update_columns(last_heartbeat_at: SQDbTime.now) }
    end
  end
end
HOST = ENV.fetch("HOSTNAME_TAG", "?")
def log(*a) = $stdout.syswrite("#{HOST} #{Time.now.utc.strftime('%H:%M:%S')} #{a.join(' ')}\n")

class LongJob < ActiveJob::Base
  queue_as :work
  def perform(id, secs)
    log "START", id
    sleep secs
    log "END", id
  end
end

case ARGV[0]
when "setup"
  schema = Gem.loaded_specs["solid_queue"].full_gem_path + "/lib/generators/solid_queue/install/templates/db/queue_schema.rb"
  ActiveRecord::Migration.suppress_messages { load schema } unless ActiveRecord::Base.connection.table_exists?(:solid_queue_jobs)
  log "schema ok solid_queue=#{SolidQueue::VERSION} alive_threshold=#{SolidQueue.process_alive_threshold} heartbeat=#{SolidQueue.process_heartbeat_interval}"
when "enqueue"
  ARGV[1].to_i.times { |i| LongJob.perform_later(i, ARGV[2].to_i) }
  log "enqueued", ARGV[1]
when "supervise"
  # Same config on every host, like running bin/jobs on each app server.
  SolidQueue::Supervisor.start(mode: :fork, config_file: "/app/config/queue.yml", skip_recurring: true)
when "report"
  c = ActiveRecord::Base.connection
  log "jobs finished=#{SolidQueue::Job.where.not(finished_at: nil).count} total=#{SolidQueue::Job.count}"
  log "claimed=#{SolidQueue::ClaimedExecution.count} failed=#{SolidQueue::FailedExecution.count} ready=#{SolidQueue::ReadyExecution.count}"
  SolidQueue::FailedExecution.find_each { |f| log "FAILED job=#{f.job_id} args=#{f.job.arguments['arguments'].inspect rescue '?'} err=#{f.exception_class}: #{f.message.to_s[0,120]}" }
  SolidQueue::Process.find_each { |p| log "PROCESS #{p.kind} host=#{p.hostname} pid=#{p.pid} last_hb=#{p.last_heartbeat_at.utc.strftime('%H:%M:%S')}" }
end
