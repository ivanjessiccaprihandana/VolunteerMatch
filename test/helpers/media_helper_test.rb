require "test_helper"

class MediaHelperTest < ActionView::TestCase
  test "icon is inline, hidden from screen readers, and keeps inner shape sizes" do
    svg = icon("calendar")

    assert svg.start_with?('<svg class="icon" aria-hidden="true" focusable="false"')
    assert_no_match(/<svg[^>]*\swidth=/, svg)
    assert_match(/<rect[^>]*width="18"/, svg)
  end

  test "every category has a photo and an icon that exist" do
    VolunteerEvent::CATEGORIES.each do |category|
      assert Rails.root.join("app/assets/images", category_photo_path(category)).exist?, "missing photo for #{category}"
      assert MediaHelper::ICON_DIR.join("#{category_icon(category)}.svg").exist?, "missing icon for #{category}"
    end
  end

  test "every credited photo file exists" do
    MediaHelper::PHOTO_CREDITS.each_key do |key|
      assert Rails.root.join("app/assets/images", credited_photo_path(key)).exist?, "missing photo for #{key}"
    end
  end

  test "every photo has a credit with author, license and source" do
    MediaHelper::PHOTO_CREDITS.each do |key, credit|
      %w[title author license license_url source_url].each do |field|
        assert credit[field].present?, "#{key} is missing #{field}"
      end
    end
  end
end
