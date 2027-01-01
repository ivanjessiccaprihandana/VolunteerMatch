<p align="center">
  <img src="app/assets/images/brand/volunteermatch-mark.svg" alt="" width="120">
</p>

# VolunteerMatch

Aplikasi web Ruby on Rails yang mempertemukan relawan dengan organisasi
penyelenggara kegiatan sosial. Organisasi yang telah diverifikasi admin
mempublikasikan kegiatan, relawan mendaftar, dan kedua pihak diberi kabar
lewat email di setiap langkah.

![Screenshot](docs/screenshot.png)

> Tampilan websitenya berbahasa Inggris. Isi kegiatan memakai bahasa yang ditulis
> organisasinya.

> Mau belajar Ruby dan Rails dari proyek ini? Baca
> [docs/PANDUAN-BELAJAR.md](docs/PANDUAN-BELAJAR.md).

## Fitur

| Peran | Yang bisa dilakukan |
|---|---|
| Pengunjung | Melihat kegiatan terdekat di peta Indonesia, menjelajah lima isu lingkungan, mencari kegiatan dari menu, memfilter kegiatan (hasil berubah langsung saat mengetik), membuka detail kegiatan |
| Relawan | Daftar akun dan konfirmasi email, mengisi profil, mendaftar kegiatan dengan motivasi, membatalkan lalu mendaftar ulang, memantau status di dashboard, melihat kegiatan yang dihadiri dan jam kontribusi, menghapus akun |
| Organisasi | Membuat kegiatan sebagai draf, **mempublikasikannya setelah diverifikasi admin**, memasang foto kegiatan, mengisi titik kumpul dan barang yang perlu dibawa, menerima atau menolak pendaftar, mengubah jadwal atau membatalkan kegiatan (relawan diberi tahu otomatis), menandai relawan yang hadir |
| Admin | Meninjau organisasi baru, memberi atau mencabut verifikasi, melihat semua peserta yang mendaftar beserta statusnya |

**Email otomatis:** konfirmasi akun, reset password, pendaftar baru (ke
organisasi), diterima atau ditolak (ke relawan), relawan membatalkan (ke
organisasi), jadwal atau lokasi berubah (ke relawan), kegiatan dibatalkan (ke
relawan), dan pengingat dalam 24 jam sebelum kegiatan (ke relawan yang
diterima).

### Aturan bisnis

- Password 8 sampai 72 karakter. Email dinormalisasi ke huruf kecil dan harus unik.
- Login hanya bisa dilakukan setelah email dikonfirmasi.
- Kegiatan baru memilih satu dari lima isu: Mountains, Coast and sea, Forests,
  Wildlife, atau Waste. Di database isu disimpan dengan nama aslinya (Gunung dan
  seterusnya), labelnya ada di `config/locales/en.yml`. Kegiatan lama tetap menyimpan kategori lamanya, tetap
  tampil di "All causes", dan bisa dipindahkan ke isu baru lewat tombol Edit.
- Kegiatan baru wajib memilih provinsi, supaya muncul di peta beranda. Kegiatan
  lama tanpa provinsi tetap ada di daftar kegiatan.
- Kegiatan baru harus dimulai di masa mendatang. Waktu selesai harus setelah
  waktu mulai, dan batas pendaftaran harus sebelum waktu mulai.
- Semua waktu dimasukkan dan ditampilkan dalam **WIB (Asia/Jakarta)** dan
  disimpan sebagai UTC.
- Kapasitas tidak bisa terlampaui, termasuk saat dua orang menekan "Approve"
  bersamaan (row lock di database), dan tidak bisa diturunkan di bawah jumlah
  relawan yang sudah diterima.
- Satu relawan hanya punya satu pendaftaran aktif per kegiatan. Setelah
  membatalkan, relawan boleh mendaftar lagi.
- Pendaftaran tidak bisa dibatalkan, diterima, atau ditolak setelah kegiatan
  dimulai.
- Kehadiran hanya bisa ditandai untuk relawan yang diterima, setelah kegiatan
  dimulai. Jam kontribusi dihitung dari durasi kegiatan.
- Kegiatan yang sudah punya pendaftar tidak bisa dihapus atau dikembalikan ke
  draf, hanya ditutup atau dibatalkan. Pembatalan bersifat final.
- Organisasi yang mengganti nama harus diverifikasi ulang oleh admin.
- Akun tidak bisa dihapus selama masih terikat kegiatan mendatang: relawan
  dengan pendaftaran aktif, atau organisasi dengan relawan aktif.
- Email dan telepon relawan baru terlihat oleh organisasi setelah pendaftaran
  **diterima**.

## Teknologi

Ruby 3.3 · Rails 8.1 · PostgreSQL · Puma · Solid Queue (antrean email) ·
Hotwire (Turbo/Stimulus) · Sprockets · Minitest · RuboCop (gaya Rails) ·
Sentry (opsional) · Docker · GitHub Actions

## Menjalankan di komputer lokal (Windows)

Prasyarat: Ruby 3.3 (disarankan 3.3.14 atau lebih baru, karena 3.3.2 memiliki
celah keamanan), PostgreSQL, dan Git.

```powershell
# 1. Simpan password PostgreSQL sekali saja, lalu tutup dan buka ulang terminal/VS Code
[Environment]::SetEnvironmentVariable('VOLUNTEERMATCH_DATABASE_PASSWORD', '<password>', 'User')

# 2. Install gem dan siapkan database
bundle install
bin/rails db:prepare
bin/rails db:seed      # data demo: admin, organisasi, relawan, dan beberapa kegiatan

# 3. Jalankan server
bin/rails server
```

Buka http://localhost:3000. Akun demo (password `password123`):

| Peran | Email |
|---|---|
| Admin | admin@example.com |
| Organisasi (terverifikasi) | org@example.com |
| Organisasi (belum diverifikasi) | org-baru@example.com |
| Relawan | relawan@example.com |

Di development, email tidak benar-benar dikirim. Setiap email disimpan sebagai
file di `tmp/mails/<alamat-penerima>`. Buka file itu untuk mengambil tautan
konfirmasi atau reset password.

Variabel opsional untuk koneksi lokal: `VOLUNTEERMATCH_DATABASE_HOST`
(default `127.0.0.1`), `VOLUNTEERMATCH_DATABASE_PORT` (5432), dan
`VOLUNTEERMATCH_DATABASE_USERNAME` (postgres).

## Testing

```powershell
bin/rails test:all                        # unit, controller, mailer, job, dan system test
bundle exec rubocop                       # gaya kode (rubocop-rails-omakase)
bundle exec brakeman --no-pager           # analisis keamanan kode
bundle exec bundler-audit check --update  # gem dengan celah keamanan yang diketahui
```

System test memakai driver `rack_test`, jadi tidak butuh Chrome. Keempat
perintah di atas juga dijalankan otomatis oleh GitHub Actions
([.github/workflows/ci.yml](.github/workflows/ci.yml)) di setiap pull request,
ditambah build image Docker. Dependabot membuka pull request mingguan untuk
memperbarui gem, GitHub Actions, dan image Docker.

## Deploy ke production

Aplikasi dikemas sebagai image Docker dan bisa dijalankan di VPS, Render,
Railway, Fly.io, atau platform container lain.

### 1. Siapkan konfigurasi

```bash
cp .env.example .env
```

Isi `.env`. Penjelasan lengkap setiap variabel ada di
[.env.example](.env.example).

| Variabel | Wajib | Keterangan |
|---|---|---|
| `SECRET_KEY_BASE` | ya | Buat dengan `bin/rails secret` |
| `APP_HOST` | ya | Domain publik, misalnya `volunteermatch.example.org`. Dipakai untuk tautan email dan pemblokiran host lain |
| `DATABASE_URL` / `POSTGRES_PASSWORD` | ya | Koneksi PostgreSQL |
| `SMTP_ADDRESS`, `SMTP_PORT`, `SMTP_USERNAME`, `SMTP_PASSWORD` | ya | Server SMTP (Brevo, Mailgun, SendGrid, SES, Gmail app password, dan sejenisnya) |
| `MAIL_FROM` | ya | Alamat pengirim email |
| `PRIVACY_CONTACT_EMAIL` | disarankan | Ditampilkan di halaman Kebijakan Privasi |
| `SENTRY_DSN` | opsional | Monitoring error. Data pribadi tidak dikirim ke Sentry |
| `WEB_CONCURRENCY`, `RAILS_MAX_THREADS` | opsional | Jumlah proses dan thread Puma |
| `JOB_CONCURRENCY` | opsional | Jumlah proses pengirim email Solid Queue (default 1) |

### 2. Jalankan

Dengan docker-compose (aplikasi dan PostgreSQL sekaligus):

```bash
docker compose up -d --build
docker compose exec web bin/rails admin:create EMAIL=admin@domainanda.org PASSWORD='...' NAME="Admin"
```

Atau di platform yang menyediakan PostgreSQL terkelola: build dari
`Dockerfile` lalu set environment variable di atas. Migrasi database
dijalankan otomatis saat container start (`bin/docker-entrypoint`).

Email dikirim di latar belakang oleh **Solid Queue**. Antreannya disimpan di
database yang sama, jadi email tidak hilang saat restart atau deploy. Image
Docker menjalankan Solid Queue di dalam Puma (`SOLID_QUEUE_IN_PUMA=1`),
sehingga satu container sudah cukup. Untuk trafik besar, jalankan `bin/jobs`
sebagai proses terpisah dan hapus variabel tersebut.

### 3. HTTPS

Aplikasi memaksa HTTPS (`force_ssl`, HSTS, dan cookie `secure`) dan
mengasumsikan ada proxy TLS di depannya, misalnya load balancer platform,
Caddy, NGINX, atau Cloudflare. Endpoint `/up` dipakai sebagai health check.

### Checklist sebelum launch

- [ ] `.env` terisi, `SECRET_KEY_BASE` unik, dan file `.env` tidak ikut di-commit
- [ ] Domain dan sertifikat TLS aktif, serta `APP_HOST` sesuai domain
- [ ] Email uji terkirim: daftar akun baru lalu cek email konfirmasinya
- [ ] Akun admin pertama sudah dibuat dengan `bin/rails admin:create`
- [ ] Backup database harian sudah berjalan (lihat bawah)
- [ ] `SENTRY_DSN` terisi agar error production terlihat
- [ ] Teks [Kebijakan Privasi](app/views/pages/privacy.html.erb) dan
      [Syarat Penggunaan](app/views/pages/terms.html.erb) sudah ditinjau
      oleh pihak yang memahami UU PDP

## Backup database dan foto

Gunakan backup otomatis dari penyedia database jika ada (Render, Railway, RDS,
dan sejenisnya). Untuk docker-compose di VPS, jadwalkan dump harian dengan cron:

```bash
# /etc/cron.d/volunteermatch-backup: setiap hari 02:00, simpan 14 hari
0 2 * * * root cd /srv/volunteermatch && docker compose exec -T db pg_dump -U volunteermatch -Fc volunteermatch_production > backups/vm-$(date +\%F).dump && find backups -name 'vm-*.dump' -mtime +14 -delete
```

Pulihkan dengan:

```bash
docker compose exec -T db pg_restore -U volunteermatch -d volunteermatch_production --clean < backups/vm-YYYY-MM-DD.dump
```

Foto kegiatan disimpan di folder `storage`, bukan di database, jadi perlu
dibackup juga:

```bash
docker compose exec -T web tar -C /rails/storage -czf - . > backups/foto-YYYY-MM-DD.tar.gz
```

Pulihkan dengan:

```bash
docker compose exec -T web tar -C /rails/storage -xzf - < backups/foto-YYYY-MM-DD.tar.gz
```

Di platform container seperti Render atau Railway, pasang disk tetap di
`/rails/storage`. Tanpa itu, foto hilang setiap kali deploy.

Simpan salinan backup di luar server (object storage) dan uji proses restore
secara berkala.

## Keamanan

- Password di-hash dengan bcrypt. Login memakai `authenticate_by` sehingga
  waktu responsnya sama, baik email terdaftar maupun tidak.
- Token konfirmasi email dan reset password ditandatangani dan kedaluwarsa
  sendiri (2 hari dan 30 menit). Token reset tidak berlaku lagi begitu
  password diganti.
- Rate limiting untuk login, registrasi, reset password, dan kirim ulang
  konfirmasi.
- Form lupa password dan kirim ulang konfirmasi selalu memberi jawaban yang
  sama, sehingga tidak bisa dipakai untuk mengecek apakah sebuah email terdaftar.
- Session di-reset saat login. CSRF aktif.
- Content Security Policy ketat dengan nonce. HTTPS dan HSTS dipaksa di production.
- Email dan nomor telepon disaring dari log.
- Otorisasi: organisasi hanya bisa mengelola kegiatan miliknya, dan role
  admin tidak bisa dipilih saat registrasi.

## Struktur singkat

```
app/controllers/
  admin/organizations_controller.rb  verifikasi organisasi
  admin/registrations_controller.rb  daftar peserta semua kegiatan
  volunteer_events_controller.rb     CRUD kegiatan, pencarian, pagination
  event_registrations_controller.rb  daftar, terima, tolak, batal, hadir
  sessions / users / password_resets / email_confirmations / accounts
app/models/
  user.rb                 akun, role, token email dan password
  volunteer_event.rb      aturan kegiatan, notifikasi pembatalan
  event_registration.rb   aturan pendaftaran, lock kapasitas, notifikasi
app/mailers/              UserMailer, RegistrationMailer
app/jobs/event_reminder_job.rb  pengingat kegiatan, berjalan setiap jam
app/helpers/media_helper.rb  ikon, foto isu, dan kredit foto
config/locales/en.yml     label isu, status, dan pesan validasi
config/provinces.yml      provinsi dan titiknya di peta
config/photo_credits.yml  fotografer dan lisensi setiap foto
lib/tasks/admin.rake      bin/rails admin:create
public/404.html, 500.html halaman error statis
```

## Foto, video, ikon, dan huruf

Foto dan video berasal dari Wikimedia Commons (CC BY dan CC BY-SA). Nama pembuat
dan lisensinya tercantum di halaman `/photo-credits`, yang dibuat dari
[config/photo_credits.yml](config/photo_credits.yml). Setiap foto punya dua
ukuran: `nama.jpg` (1920 piksel) dan `nama-kecil.jpg` (800 piksel, untuk HP dan
kartu). Saat menambah foto, tambahkan juga kreditnya di file itu. Ikon dari
[Lucide](https://lucide.dev) (ISC), serta huruf Marcellus dan Montserrat
(SIL OFL), disimpan langsung di repositori.

## Keterbatasan yang diketahui

- Setiap kegiatan hanya bisa punya satu foto. Foto dikecilkan di browser
  sebelum dikirim. Tanpa JavaScript, foto di atas 2 MB ditolak dan lokasi GPS
  di dalam foto tidak terhapus.
- Admin belum bisa menghapus foto kegiatan milik organisasi.
- Rate limit disimpan di file cache lokal, sehingga hanya berlaku per server.
  Jika menjalankan lebih dari satu server, gunakan Redis atau Solid Cache.
- Belum ada fitur moderasi kegiatan atau laporan penyalahgunaan dari pengguna.

## Author

**Ivan Dhany Jessicca Prihandana** · [GitHub @ivanjessiccaprihandana](https://github.com/ivanjessiccaprihandana)
