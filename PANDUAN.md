# Panduan Pasang Sentosa ERP (gratis)

Isi folder: `index.html` (aplikasi), `config.js` (pengaturan), `schema.sql` (struktur database), `update-1.sql` (pembaruan untuk yang sudah terlanjur memasang).

## 1. Buat database (Supabase)
1. Daftar di supabase.com, klik **New project**. Pilih region Singapore, catat kata sandi database.
2. Buka **SQL Editor** > **New query**. Salin seluruh isi `schema.sql`, tempel, klik **Run**. Harus muncul "Success".
3. Buka **Authentication** > **Providers** > **Email**, matikan **Confirm email** (supaya bisa langsung masuk), lalu simpan.
4. Buka **Project Settings** > **API**. Salin **Project URL** dan **anon public key**.

## 2. Isi config.js
Buka `config.js` dengan Notepad, ganti kedua tulisan `ISI_...` dengan URL dan key tadi. Key "anon" memang boleh publik, datanya dilindungi aturan keamanan (RLS) dari `schema.sql`. Jangan pernah memakai key "service_role".

Jika Anda sudah pernah menjalankan `schema.sql` versi lama, cukup jalankan `update-1.sql` (menambah tabel penggajian).

## 3. Online-kan (Vercel)
1. Daftar di github.com, buat **New repository**, lalu **Add file > Upload files** dan unggah ketiga file.
2. Daftar di vercel.com dengan akun GitHub, klik **Add New > Project**, pilih repository tadi, lalu **Deploy** (Framework: Other, tanpa pengaturan lain).
3. Anda mendapat alamat seperti `nama-anda.vercel.app`.

Alternatif lebih cepat: buka app.netlify.com/drop, lalu seret folder ini ke halaman itu.

## 4. Pemakaian pertama
1. Buka alamat aplikasi, klik **Daftar** dengan email Anda. Pengguna pertama otomatis menjadi **admin**.
2. Pengguna lain mendaftar sendiri, lalu admin mengatur peran di menu **Pengguna**: `hr` (data SDM), `finance` (akun/jurnal), `admin` (semua), `staff` (belum ada akses).

## Catatan
- Paket gratis Supabase menghentikan sementara project yang tidak dipakai selama 7 hari. Buka lagi dari dashboard Supabase untuk mengaktifkan.
- Data yang ada di prototipe lama (tersimpan di browser) tidak otomatis pindah. Masukkan ulang atau minta saya membuatkan fitur impor.
