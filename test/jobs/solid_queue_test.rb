require "test_helper"

# Production delivers email through Solid Queue. This proves the queue tables
# exist in the main database and that a mail job is stored there, which is
# what lets it survive a restart.
class SolidQueueTest < ActiveSupport::TestCase
  test "a confirmation email is stored as a job in the database" do
    user = create_user(confirmed: false)
    original_adapter = ActiveJob::Base.queue_adapter
    ActiveJob::Base.queue_adapter = :solid_queue

    assert_difference -> { SolidQueue::Job.count }, 1 do
      UserMailer.with(user: user).email_confirmation.deliver_later
    end

    job = SolidQueue::Job.last
    assert_equal "ActionMailer::MailDeliveryJob", job.class_name
    assert_equal "default", job.queue_name
  ensure
    ActiveJob::Base.queue_adapter = original_adapter
  end
end
