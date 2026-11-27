# GAN CELL & Agen BSI Smart

Aplikasi Flutter Android untuk pencatatan kas konter dan layanan agen.

## Fitur versi awal
- Dashboard saldo kas dan deposit
- Pengaturan saldo awal terpisah dari dashboard
- Pencatatan transaksi, modal, harga jual, dan laba
- Pencatatan hutang pelanggan
- Pencatatan pengeluaran
- Ringkasan laporan
- Penyimpanan lokal pada perangkat

## Build APK melalui GitHub Actions
1. Upload seluruh isi folder proyek ini ke repository GitHub `gan-cell-app`.
2. Buka tab **Actions** pada repository.
3. Pilih workflow **Build GAN CELL APK**.
4. Tekan **Run workflow** dan tunggu sampai selesai.
5. Buka hasil run yang berhasil, bagian **Artifacts**, unduh `gan-cell-release-apk`.
6. Ekstrak ZIP artifact dan pasang `app-release.apk` di Android.

## Catatan penting
Versi ini adalah prototipe pencatatan lokal pada satu perangkat. Data belum tersinkron antar-HP dan belum terhubung ke API provider atau BSI. Jangan gunakan sebagai pembukuan produksi sebelum backup, sinkronisasi cloud, autentikasi, validasi transaksi, dan pengujian disiapkan.
