# The home page map needs a province. Existing events get one when their
# free-text place names a well-known city; others stay empty until edited.
class AddProvinceToVolunteerEvents < ActiveRecord::Migration[8.1]
  PLACES = {
    "Jakarta" => "Jakarta",
    "West Java" => "Bandung|Lembang|Cimahi|Bekasi|Bogor|Depok|Sukabumi|Garut|Cirebon",
    "Central Java" => "Semarang|Solo|Surakarta|Magelang",
    "Yogyakarta" => "Yogyakarta|Bantul|Sleman|Gunungkidul",
    "East Java" => "Surabaya|Malang|Banyuwangi|Probolinggo",
    "Bali" => "Bali|Denpasar",
    "Central Kalimantan" => "Palangka Raya",
    "North Sumatra" => "Medan",
    "South Sulawesi" => "Makassar"
  }.freeze

  def up
    add_column :volunteer_events, :province, :string

    PLACES.each do |province, places|
      execute <<~SQL
        UPDATE volunteer_events SET province = #{connection.quote(province)}
        WHERE province IS NULL AND location ~* #{connection.quote("\\m(#{places})\\M")}
      SQL
    end
  end

  def down
    remove_column :volunteer_events, :province
  end
end
