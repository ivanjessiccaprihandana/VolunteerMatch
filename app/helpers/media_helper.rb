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

  # Photo shown for a category until organizations can upload their own.
  def category_photo_path(category)
    key = PHOTO_CREDITS.key?(category) ? category : "Lainnya"
    "photos/#{key.downcase}.jpg"
  end

  def category_icon(category)
    {
      "Lingkungan" => "leaf",
      "Pendidikan" => "book-open",
      "Kesehatan" => "heart-pulse",
      "Sosial" => "users",
      "Bencana" => "life-buoy",
      "Hewan" => "paw-print"
    }.fetch(category, "hand-heart")
  end

  # One line on what volunteering in a category usually looks like.
  def category_blurb(category)
    {
      "Lingkungan" => "Bersih sungai dan pantai, menanam pohon, memilah sampah.",
      "Pendidikan" => "Mengajar anak, mendampingi taman baca, kelas keterampilan.",
      "Kesehatan" => "Donor darah, posyandu, dan penyuluhan kesehatan warga.",
      "Sosial" => "Dapur umum, pendampingan lansia, kerja bakti kampung.",
      "Bencana" => "Posko pengungsian, logistik bantuan, sekolah darurat.",
      "Hewan" => "Pelepasan tukik, penyelamatan satwa, penampungan hewan."
    }.fetch(category, "Kegiatan komunitas lain yang butuh tangan tambahan.")
  end

  # Credits are keyed by category name or by file name (hero, gotong-royong).
  def credited_photo_path(key)
    VolunteerEvent::CATEGORIES.include?(key) ? category_photo_path(key) : "photos/#{key}.jpg"
  end

  def photo_usage(key)
    {
      "hero" => "foto utama beranda",
      "gotong-royong" => "latar ajakan untuk penyelenggara"
    }.fetch(key, "kategori #{key}")
  end

  def photo_credit(key)
    PHOTO_CREDITS.fetch(key)
  end
end
