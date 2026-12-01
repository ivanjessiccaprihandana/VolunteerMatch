# Puma serves each request on a thread. The thread count should match the
# Active Record pool size (RAILS_MAX_THREADS, see config/database.yml).
max_threads_count = ENV.fetch("RAILS_MAX_THREADS", 5)
min_threads_count = ENV.fetch("RAILS_MIN_THREADS", max_threads_count)
threads min_threads_count, max_threads_count

# Give the debugger time in development before Puma kills a worker.
worker_timeout 3600 if ENV.fetch("RAILS_ENV", "development") == "development"

port ENV.fetch("PORT", 3000)
environment ENV.fetch("RAILS_ENV", "development")
pidfile ENV.fetch("PIDFILE", "tmp/pids/server.pid")

# In production on Linux, fork WEB_CONCURRENCY worker processes. Windows has
# no fork, so it runs a single process.
if ENV["RAILS_ENV"] == "production" && !Gem.win_platform?
  workers ENV.fetch("WEB_CONCURRENCY", 2)
  preload_app!
end

# Allow `bin/rails restart`.
plugin :tmp_restart

# Run the Solid Queue supervisor inside Puma, so one container serves pages and
# sends emails. The Docker image sets SOLID_QUEUE_IN_PUMA=1. For more traffic,
# run bin/jobs as its own process instead.
plugin :solid_queue if ENV["SOLID_QUEUE_IN_PUMA"]
