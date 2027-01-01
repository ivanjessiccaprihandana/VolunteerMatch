require "test_helper"

class MediaHelperTest < ActionView::TestCase
  test "icon is inline, hidden from screen readers, and keeps inner shape sizes" do
    svg = icon("calendar")

    assert svg.start_with?('<svg class="icon" aria-hidden="true" focusable="false"')
    assert_no_match(/<svg[^>]*\swidth=/, svg)
    assert_match(/<rect[^>]*width="18"/, svg)
  end

  test "every issue has its own photo, small photo, label and blurb" do
    VolunteerEvent::ISSUES.each do |issue|
      assert_photo category_photo_path(issue)
      assert_photo category_photo_path(issue, small: true)
      assert_not_equal issue, issue_label(issue)
      assert issue_blurb(issue).present?
    end

    assert_equal VolunteerEvent::ISSUES.size, VolunteerEvent::ISSUES.map { |issue| category_photo_path(issue) }.uniq.size
  end

  test "events with an older category fall back to the Bromo landscape" do
    assert_equal "photos/bromo.jpg", category_photo_path("Pendidikan")
    assert_photo "photos/bromo.jpg"
    assert_photo "photos/bromo-kecil.jpg"
  end

  test "an unknown category keeps its own name" do
    assert_equal "Sesuatu", issue_label("Sesuatu")
  end

  test "every photo in use is credited" do
    assert_equal [ *VolunteerEvent::ISSUES, "bromo" ].sort, MediaHelper::PHOTO_CREDITS.keys.sort
  end

  test "every photo has a credit with author, license and source" do
    MediaHelper::PHOTO_CREDITS.each do |key, credit|
      %w[title author license license_url source_url].each do |field|
        assert credit[field].present?, "#{key} is missing #{field}"
      end
    end
  end

  private

  def assert_photo(path)
    assert Rails.root.join("app/assets/images", path).exist?, "missing #{path}"
  end
end
