require "test_helper"

class VolunteerEventPhotoTest < ActiveSupport::TestCase
  setup do
    organization = create_user(name: "Organisasi Foto", role: :organization)
    @event = organization.volunteer_events.create!(default_event_attributes)
  end

  test "accepts a jpg and removes the file with the event" do
    @event.update!(photo: photo_upload)
    assert @event.photo_stored?

    perform_enqueued_jobs { @event.destroy! }
    assert_equal 0, ActiveStorage::Blob.count
  end

  test "rejects a file that is only named like a photo" do
    fake = { io: StringIO.new("<script>alert(1)</script>"), filename: "foto.jpg", content_type: "image/jpeg" }

    assert_not @event.update(photo: fake)
    assert_includes @event.errors[:photo], "harus berupa file JPG, PNG, atau WebP"
    assert_not @event.photo_stored?
  end

  test "rejects a photo over the size limit" do
    big = File.binread(PHOTO_FILE) + ("0" * VolunteerEvent::PHOTO_MAX_BYTES)

    assert_not @event.update(photo: { io: StringIO.new(big), filename: "besar.jpg" })
    assert_includes @event.errors[:photo], "terlalu besar. Maksimal 2 MB"
  end

  test "a new photo alone sends no email, but a new time saved with it does" do
    @event.event_registrations.create!(volunteer: create_user, motivation: "Ingin membantu.")

    assert_no_enqueued_emails { @event.update!(photo: photo_upload) }
    assert_enqueued_emails 1 do
      @event.update!(photo: photo_upload, starts_at: @event.starts_at + 1.hour)
    end
  end

  test "cancelling together with a new photo still tells the volunteers" do
    @event.event_registrations.create!(volunteer: create_user, motivation: "Ingin membantu.")

    assert_enqueued_emails(1) { @event.update!(photo: photo_upload, status: :cancelled) }
    assert @event.saved_change_to_status?(to: "cancelled")
  end
end
