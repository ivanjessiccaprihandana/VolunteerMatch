require "test_helper"

class EventPhotosTest < ActionDispatch::IntegrationTest
  setup do
    @organization = create_user(name: "Organisasi Foto", role: :organization)
    @event = @organization.volunteer_events.create!(default_event_attributes)
    login_as(@organization)
  end

  test "an uploaded photo replaces the issue photo on the list, the page and link previews" do
    patch volunteer_event_url(@event), params: { volunteer_event: { photo: photo_upload, photo_description: "Relawan menanam pohon" } }
    assert_redirected_to @event

    path = rails_storage_proxy_path(@event.reload.photo)
    get volunteer_event_url(@event)
    assert_select "img.hero__photo[src=?][alt=?]", path, "Relawan menanam pohon"
    assert_select "meta[property='og:image'][content=?]", rails_storage_proxy_url(@event.photo)
    get volunteer_events_url
    assert_select ".event-card img[src=?]", path
    get root_url
    assert_select ".event-card img[src=?]", path

    get path
    assert_response :success
    assert_equal "image/jpeg", response.media_type
  end

  test "an event can be created with a photo" do
    attributes = default_event_attributes.merge(photo: photo_upload)

    assert_difference("ActiveStorage::Attachment.count", 1) { post volunteer_events_url, params: { volunteer_event: attributes } }
  end

  test "the owner can remove the photo" do
    @event.update!(photo: photo_upload)

    patch volunteer_event_url(@event), params: { remove_photo: "1", volunteer_event: { title: "Judul baru" } }

    assert_not @event.reload.photo.attached?
    get volunteer_event_url(@event)
    assert_select "img.photo--hutan"
  end

  test "saving without choosing a file keeps the photo" do
    @event.update!(photo: photo_upload)

    patch volunteer_event_url(@event), params: { volunteer_event: { title: "Judul baru", photo: "" } }

    assert @event.reload.photo.attached?
  end

  test "a rejected file shows the form again" do
    fake = Rack::Test::UploadedFile.new(StringIO.new("bukan foto"), "image/jpeg", original_filename: "foto.jpg")

    patch volunteer_event_url(@event), params: { volunteer_event: { photo: fake } }
    assert_response :unprocessable_entity
    assert_select ".error-summary li", /JPG, PNG, atau WebP/
  end

  test "another organization can neither change the photo nor reuse its address" do
    @event.update!(photo: photo_upload)
    other = create_user(name: "Organisasi Lain", role: :organization)
    own_event = other.volunteer_events.create!(default_event_attributes)
    login_as(other)

    patch volunteer_event_url(own_event), params: { volunteer_event: { photo: @event.photo.signed_id } }
    assert_not own_event.reload.photo.attached?

    assert_raises(ActiveRecord::RecordNotFound) do
      patch volunteer_event_url(@event), params: { remove_photo: "1", volunteer_event: { title: "Diambil" } }
    end
    assert @event.reload.photo.attached?
  end

  test "the built-in upload address is closed" do
    assert_no_difference("ActiveStorage::Blob.count") do
      post rails_direct_uploads_url, params: { blob: { filename: "a.jpg", byte_size: 1, checksum: "x", content_type: "image/jpeg" } }
    end
    assert_response :not_found
  end
end
