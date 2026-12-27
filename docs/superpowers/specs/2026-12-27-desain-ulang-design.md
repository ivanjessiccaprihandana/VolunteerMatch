# Rancangan desain ulang VolunteerHub

Tanggal: 27 Desember 2026. Status: **menunggu persetujuan**, website belum diubah.
Acuan tampilan: contoh F di `tmp/desain/f.html` (http://localhost:8123/f.html).

## Tujuan

Website sekarang terasa kaku dan mirip situs instansi. Tampilan baru harus modern, sinematik, dan
bisa dimainkan, dengan rasa seperti charitywater.org, memakai warna logo, dan fokus ke isu lingkungan.
Pengunjung harus cepat paham isunya, lalu menemukan kegiatan yang bisa diikuti.

**Bukan bagian pekerjaan ini:** donasi, unggah foto oleh organisasi, peta, mode gelap, perubahan
aturan pendaftaran, dan perubahan email.

**Dianggap gagal kalau:** data lama hilang, pendaftaran jadi lebih sulit, halaman lambat di HP,
atau angka di halaman tidak sesuai data sebenarnya.

## Gaya bersama

| Unsur | Keputusan |
|---|---|
| Warna | Biru logo `#14508c`, biru malam `#0e2238`, kuning logo `#f5b841`, putih. Tombol utama kuning dengan tulisan biru malam. Kuning tidak dipakai untuk tulisan di atas putih. |
| Huruf | Marcellus untuk judul, Montserrat untuk isi. Dua-duanya disimpan di website sendiri. |
| Foto kegiatan | Bingkai Daun: dua sudut berlawanan melengkung, berbalik saat disentuh kursor. |
| Foto besar | Selebar layar dengan judul di atasnya. Hanya di beranda, detail kegiatan, dan halaman masuk. |
| Gerakan | Video Bromo dan perpindahan adegan saja. Tidak ada bagian yang muncul satu per satu saat digulir. Pengaturan "kurangi gerakan" di perangkat dihormati. |

Foto yang tidak dipakai: gotong royong, bersih kampung, anak SD, dan bersih sungai.

## Lima isu

Gunung, Pantai dan laut, Hutan, Sampah, Satwa. Kelimanya menggantikan tujuh kategori lama saat
organisasi membuat kegiatan.

**Data lama tetap aman.** Tidak ada kegiatan yang dihapus atau dipindahkan otomatis:

- Kegiatan berkategori lama (Lingkungan, Pendidikan, Kesehatan, dan lainnya) menyimpan kategorinya,
  tetap bisa dibuka, dan tetap muncul di "Semua".
- Kegiatan lama tidak muncul saat pengunjung menyaring per isu, sampai penyelenggara memilih isu baru
  lewat tombol Edit. "Lingkungan" terlalu luas untuk ditebak otomatis masuk isu yang mana.
- Saat kegiatan lama diedit, kategori lamanya tetap ada di pilihan, jadi menyimpan perubahan lain
  tidak memaksa penyelenggara mengganti kategori.
- Kegiatan baru hanya bisa memakai lima isu.

## Halaman

### Beranda

Urutannya sama dengan contoh F:

1. **Garis kuning** berisi jumlah kegiatan yang benar-benar masih membuka pendaftaran. Hilang kalau nol.
2. **Pembuka:** satu foto mangrove diam, "Turun tangan untuk alam", tombol "Cari kegiatan".
3. **Video Bromo:** tanpa suara, berulang, ada tombol jeda, berhenti saat tidak terlihat. Di HP dan
   pada mode "kurangi gerakan", yang tampil foto diam dan videonya tidak diunduh.
4. **Lima adegan isu** setinggi satu layar, diganti lewat tombol, panah, atau geseran. Tanpa
   JavaScript, kelimanya tampil berurutan. Tiap adegan menuju daftar kegiatan isu itu.
5. **Kegiatan terdekat:** maksimal enam, dengan tombol saring per isu yang mengambil data dari server,
   jadi hasilnya tetap benar walau kegiatannya banyak. Lalu "Lihat semua kegiatan".
6. **Jejak relawan:** mosaik foto berbentuk logo dengan jumlah relawan hadir dan jam nyata. Angkanya
   disembunyikan kalau masih nol.
7. **Ajakan untuk organisasi**, lalu footer.

Kotak pencarian besar, galeri tujuh bidang, dan agenda dua minggu di beranda sekarang diganti nomor 4
dan 5. Pencarian lengkap tetap ada di halaman Kegiatan.

### Daftar kegiatan

```
Kegiatan relawan
[Semua] [Gunung] [Pantai dan laut] [Hutan] [Sampah] [Satwa]
Kata kunci ________  Lokasi ________  Tanggal ________
12 kegiatan ditemukan
(daun) 11 Jan       (daun) 14 Jan       (daun) 18 Jan
Judul, tempat       Judul, tempat       Judul, tempat
Sisa 8 tempat       Sisa 3 tempat       Penuh
```

Isu dipilih lewat tombol, bukan menu turun. Hasil tetap berubah tanpa memuat ulang halaman dan tetap
12 per halaman. Daftar milik organisasi pindah ke Dashboard supaya halaman ini hanya untuk mencari.

### Detail kegiatan

Foto isu selebar layar dengan judul, tanggal, dan nama penyelenggara. Di bawahnya dua kolom: cerita dan
perlengkapan di kiri; waktu, titik kumpul, sisa tempat, dan pendaftaran di kanan. Di HP, bagian
pendaftaran muncul sebelum cerita. Daftar pendaftar untuk penyelenggara tetap di halaman ini, dengan
semua fungsi yang ada: terima, tolak, tandai hadir.

### Masuk, daftar, dan lupa password

Layar terbagi dua: foto alam di satu sisi, formulir di sisi lain. Di HP hanya formulir. Kalimat iklan
dan daftar keunggulan di halaman masuk dihapus.

### Dashboard

- **Relawan:** kegiatan berikutnya paling atas dan paling besar, lalu jam dan jumlah kehadiran, lalu
  riwayat pendaftaran.
- **Organisasi:** daftar kegiatan sendiri beserta jumlah pendaftar yang menunggu jawaban, dan tombol
  "Buat kegiatan".
- **Admin:** jumlah organisasi yang menunggu verifikasi dan tautan ke daftarnya.

### Profil, formulir kegiatan, admin, privasi, syarat, kredit foto

Susunan dan fungsinya tetap. Yang berubah hanya warna, huruf, tombol, dan jarak. Halaman kerja sengaja
tenang, tanpa foto besar.

### Keadaan kosong

Setiap halaman kosong menyebut keadaannya dan memberi satu langkah berikutnya. Contoh saat isu Gunung
belum punya kegiatan: "Belum ada kegiatan gunung saat ini", dengan tombol "Lihat semua kegiatan".

## Foto, video, dan kredit

Semua disimpan di website sendiri karena aturan keamanannya menolak gambar dari situs lain.

| Berkas | Pembuat | Lisensi |
|---|---|---|
| Mangrove (Banda Aceh) | Irwandi wancaleu | CC BY-SA 4.0 |
| Pemadaman api (Sebangau) | DenY Krisbiyantoro | CC BY-SA 4.0 |
| Pendaki gunung (Jawa) | Rokorous | CC BY 4.0 |
| Sampah plastik (bukan di Indonesia) | Ocean Blue Project | CC BY-SA 4.0 |
| Melepas tukik (sudah ada di website) | Arie Basuki | CC BY-SA 4.0 |
| Video Bromo, dipotong dan dikecilkan | Justin Ng | CC BY 3.0 |

Halaman kredit mencantumkan semuanya, termasuk keterangan bahwa videonya sudah diubah. Video hasil
pengecilan berukuran 2,1 MB dan panjangnya sekitar 14 detik.

Sampai organisasi bisa mengunggah foto sendiri, kegiatan dengan isu yang sama memakai foto yang sama.

## Pilihan cara membangun

1. **Ubah langsung di kode sekarang, satu branch, bertahap per halaman (dipilih).** Alamat halaman,
   aturan pendaftaran, dan pengamanannya tetap, jadi risikonya paling kecil.
2. Pasang kerangka tampilan seperti Tailwind. Semua halaman harus ditulis ulang dan ada alat baru yang
   harus dirawat, tanpa hasil yang lebih bagus.
3. Buat tampilan terpisah dengan React. Interaksi di contoh F tidak memerlukannya, dan login serta
   formulir harus dibangun dua kali.

Pilihan 1 adalah usulan saya dan ikut disetujui bersama rancangan ini.

## Urutan pengerjaan

1. Huruf, warna, tombol, menu atas, footer, foto, dan kredit.
2. Lima isu dan pengamanan kategori lama.
3. Beranda.
4. Daftar dan detail kegiatan.
5. Masuk, daftar, dashboard, dan halaman lainnya.
6. Hapus gaya dan skrip lama yang tidak terpakai, lalu perbarui README.

Setiap tahap baru dianggap selesai setelah semua tes lulus dan halamannya dicek di layar lebar dan HP.
Tes baru: kategori lama tetap bisa disimpan, kegiatan baru menolak kategori lama, saringan isu di
beranda, dan angka yang disembunyikan saat nol.

## Yang diserahkan ke pembuat

Ukuran jarak, ukuran huruf di tiap lebar layar, potongan foto di HP, dan nama kelas CSS.

## Yang masih perlu izin saat pengerjaan

Mengunduh huruf Marcellus dan empat foto dari Wikimedia Commons. Nama berkas, sumber, dan ukurannya
disebutkan sebelum diunduh.
