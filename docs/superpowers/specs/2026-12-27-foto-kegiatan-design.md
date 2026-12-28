# Foto kegiatan dari organisasi

Status: disetujui 27 Desember 2026 (pilihan A).

## Tujuan

Kegiatan dengan isu yang sama sekarang memakai foto yang sama. Organisasi perlu
bisa memasang foto sendiri supaya daftar kegiatan tidak seragam.

## Pilihan yang dibandingkan

- **A. Dikecilkan di browser (dipilih).** Tanpa program tambahan, hemat kuota,
  dan lokasi GPS hilang karena foto digambar ulang. Tanpa JavaScript, foto di
  atas 2 MB ditolak dan GPS di foto kecil tetap ada.
- **B. Dikecilkan di server.** GPS selalu terhapus dan bisa beberapa ukuran,
  tetapi perlu gem baru dan libvips di laptop serta server.

## Aturan

- Satu foto per kegiatan, opsional, hanya pemilik kegiatan yang bisa mengubah.
- Hanya JPG, PNG, dan WebP, dikenali dari isi file, bukan namanya. Maksimal 2 MB.
- Browser mengecilkan foto menjadi JPG dengan sisi terpanjang 1600 piksel.
- Tanpa foto, foto isu dipakai seperti sebelumnya.
- Mengganti foto tidak mengirim email. Perubahan jadwal yang disimpan bersamaan
  tetap mengirim email.
- Foto dihapus bersama kegiatan atau akun organisasinya.
- Alamat unggah langsung bawaan Rails ditutup karena bisa dipakai tanpa login.
- Alamat foto sulit ditebak tetapi tidak dilindungi login, termasuk foto draf.

## Tidak termasuk

Galeri banyak foto, alat potong foto, dan penghapusan foto oleh admin.
