module MediaHelper
  ICON_DIR = Rails.root.join("app/assets/images/icons")
  ICONS = {} # name => cleaned SVG markup, filled on first use

  PHOTO_CREDITS = YAML.load_file(Rails.root.join("config/photo_credits.yml")).freeze

  # Inline Lucide line icon (ISC license), so it takes the text colour.
  # Only names of files shipped in app/assets/images/icons are valid.
  def icon(name, css: "icon")
    svg = ICONS[name] ||= begin
      markup = File.read(ICON_DIR.join("#{name}.svg")).sub(/<!--.*?-->/m, "").strip
      # Drop size and class from the outer <svg> tag only; inner shapes such
      # as <rect> need their own width and height.
      markup.sub(/<svg[^>]*>/) { |tag| tag.gsub(/\s(class|width|height)="[^"]*"/, "") }
    end
    svg.sub("<svg", %(<svg class="#{css}" aria-hidden="true" focusable="false")).html_safe
  end

  # The organization's own photo, or the photo of the event's issue.
  def event_photo_tag(event, sizes: "100vw", css: nil, alt: "", **options)
    return category_photo_tag(event.category, sizes: sizes, css: css, **options) unless event.photo_stored?

    image_tag rails_storage_proxy_path(event.photo), alt: alt, decoding: "async", class: css, **options
  end

  def event_photo_url(event)
    event.photo_stored? ? rails_storage_proxy_url(event.photo) : image_url(category_photo_path(event.category))
  end

  # Photo shown for an event's issue when the event has no photo of its own.
  # Events from before the five issues get the neutral Bromo landscape.
  def category_photo_path(category, small: false)
    name = VolunteerEvent::ISSUES.include?(category) ? category.parameterize : "bromo"
    "photos/#{name}#{"-kecil" if small}.jpg"
  end

  # Decorative photo in two sizes, so phones never download the large file.
  # The class lets the stylesheet choose which part stays visible when cropped.
  def category_photo_tag(category, sizes: "100vw", css: nil, **options)
    path = category_photo_path(category)
    small = category_photo_path(category, small: true)

    image_tag path,
              alt: "",
              srcset: { small => "800w", path => (path.include?("bromo") ? "1280w" : "1920w") },
              sizes: sizes,
              decoding: "async",
              class: [ css, "photo--#{File.basename(path, ".jpg")}" ],
              **options
  end

  # Categories are stored with their original names; people see these labels.
  def issue_label(category)
    t("issues.#{category}", default: category)
  end

  # One line on what volunteering for an issue usually looks like.
  def issue_blurb(issue)
    {
      "Gunung" => "Clean hiking trails and care for the springs on the slopes.",
      "Pantai dan laut" => "Plant mangroves, restore coral reefs and look after the shoreline.",
      "Hutan" => "Replant burned land and help keep the fires from coming back.",
      "Satwa" => "Release turtle hatchlings, protect habitats and support animal rescue.",
      "Sampah" => "Collect, sort and cut down waste before it reaches the sea."
    }.fetch(issue)
  end

  def photo_usage(key)
    key == "bromo" ? "the home page video and as a backup photo" : "the cause #{issue_label(key)}"
  end
end
