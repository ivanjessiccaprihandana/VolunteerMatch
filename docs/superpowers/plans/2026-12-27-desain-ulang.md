# Desain ulang VolunteerHub: langkah kerja

**Goal:** Menerapkan tampilan contoh F ke semua halaman tanpa mengubah aturan pendaftaran atau menghilangkan data.

**Architecture:** Tetap Rails, Hotwire, dan satu stylesheet. Isu menggantikan kategori lewat `VolunteerEvent::ISSUES`; kategori lama tetap tersimpan. Dua Stimulus controller baru menggantikan tiga yang lama.

**Spec:** [2026-12-27-desain-ulang-design.md](../specs/2026-12-27-desain-ulang-design.md)

Dikerjakan langsung di sesi ini, di branch `feature/desain-ulang`. Commit dilakukan pemilik project.

## Global Constraints

- CSP ketat: tanpa gaya inline dan tanpa berkas dari situs lain.
- Warna `#14508c`, `#0e2238`, `#f5b841`. Marcellus untuk judul, Montserrat untuk isi.
- Isu: Gunung, Pantai dan laut, Hutan, Sampah, Satwa.
- Tanpa foto gotong royong, bersih kampung, anak SD, atau bersih sungai.
- Tidak ada dependensi baru dan tidak ada migrasi database.

## Review Focus

1. Mengedit kegiatan berkategori lama tanpa mengganti kategorinya harus tetap berhasil.
2. `/?category=ngawur` menampilkan semua kegiatan, bukan error.
3. Beranda tanpa kegiatan sama sekali tetap tampil dan tidak menulis angka nol.
4. Kegiatan yang pendaftarannya sudah tutup tidak menawarkan sisa tempat.
5. Relawan yang kegiatannya dibatalkan tidak melihatnya sebagai "kegiatan berikutnya".

## Task 1: Dasar tampilan

Files: `application.css`, `layouts/application.html.erb`, `media_helper.rb`, `photo_credits.yml`, `photo_credits.html.erb`, `manifest.js`, `images/photos/`, `videos/bromo.webm`, `fonts/`.
Produces: `category_photo_path(category, small: false)`, `category_photo_tag(category, sizes:, **options)`, `content_for :announcement`.

- [ ] Tes: setiap isu punya foto besar dan kecil; kategori lama memakai foto Bromo; setiap foto punya kredit.
- [ ] Pasang foto 1920 dan 800 piksel, huruf, video, menu, footer.

## Task 2: Lima isu

Files: `volunteer_event.rb`, `volunteer_events/_form.html.erb`, `db/seeds.rb`, tes yang memakai kategori lama.
Produces: `VolunteerEvent::ISSUES`.

- [ ] Tes: kegiatan baru menolak "Pendidikan"; kegiatan lama bisa disimpan; formulir edit tetap memuat kategori lama.
- [ ] Validasi pilihan hanya saat kategori berubah.

## Task 3: Beranda

Files: `pages_controller.rb`, `pages/home.html.erb`, `_event_card.html.erb`, `scenes_controller.js`, `loop_video_controller.js`.

- [ ] Tes: lima adegan, saringan isu, isu tidak dikenal, keadaan kosong, angka jejak hanya bila ada.
- [ ] Hapus `agenda`, `parallax`, `horizontal_scroll`, `_agenda_row`, dan helper agenda.

## Task 4: Daftar dan detail kegiatan

Files: `volunteer_events/index.html.erb`, `show.html.erb`, `volunteer_events_controller.rb`.

- [ ] Tes: isu dipilih lewat tombol radio, daftar milik organisasi tidak lagi di sini, detail memakai foto isu.

## Task 5: Akun dan dashboard

Files: `sessions/new`, `users/new`, `password_resets/*`, `email_confirmations/new`, `dashboard_controller.rb`, `dashboard/show`, `shared/_auth_photo`.

- [ ] Tes: kegiatan berikutnya milik relawan, jumlah pendaftar yang menunggu, jumlah organisasi yang menunggu.

## Task 6: Penutup

- [ ] Hapus foto dan gaya lama, perbarui README.
- [ ] `ruby bin/rails test:all`, `rubocop`, `brakeman`; cek setiap halaman di 1366 dan 375 piksel.
