class PingWorker
  include Sidekiq::Job

  def perform(msg = "hello")
    Rails.logger.info("[PingWorker] #{msg}")
  end
end
