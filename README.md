# KosFinder 🏠📱

> **Aplikasi Pencarian dan Pengelolaan Kos Berbasis Mobile**  
> Dibuat untuk memenuhi tugas praktikum pemrograman mobile.

---

## 👨‍💻 Identitas Pengembang

- **Nama**: I Ketut Bagus Brihaspati
- **NIM**: 2415051090
- **Versi Rilis**: v0.1.0 (Versi 1)

---

## 📖 Deskripsi Aplikasi

**KosFinder** adalah aplikasi mobile berbasis Flutter yang dirancang untuk mempermudah pencarian dan penyewaan properti kos di sekitar area kampus dan perkotaan. KosFinder mengatasi masalah informasi kos yang selama ini tersebar di berbagai media sosial dan grup pesan tanpa standarisasi format, perbandingan harga, atau ketersediaan kamar yang dinamis.

### Fitur Utama

1. **Pencari Kos (Publik / Tamu - Tanpa Login)**:
   - **Katalog Kos Lengkap (*Load-All*)**: Menampilkan seluruh data kos terdaftar beserta tipe (Putra, Putri, Campur), harga bulanan, area, dan ketersediaan kamar.
   - **Label Status "Penuh" Otomatis**: Kos dengan ketersediaan kamar `0` otomatis menampilkan label status "Penuh".
   - **Pencarian Kata Kunci (*Case-Insensitive*)**: Pencarian teks bebas berdasarkan nama kos, area, atau alamat kos.
   - **Penyaringan Lanjutan (*Filter*)**: Menyaring kos berdasarkan rentang harga maksimal, tipe kos, dan *checklist* 5 fasilitas utama (WiFi, AC, Kamar Mandi Dalam, Kasur, Parkir Motor).
   - **Detail Kos & Kontak Pemilik**: Menampilkan rincian fasilitas dan nomor kontak pemilik kos dalam bentuk *selectable text* sehingga memudahkan calon penyewa menghubungi pemilik.

2. **Pemilik Kos (Autentikasi Supabase)**:
   - **Registrasi & Login**: Keamanan autentikasi kredensial email & password via Supabase Auth.
   - **Dashboard Kelola Kos Saya**: Menampilkan daftar properti kos khusus milik pemilik yang sedang aktif.
   - **Tambah Kos Baru**: Formulir terstruktur dengan validasi ketat untuk mendaftarkan kos baru.
   - **Ubah Data Kos**: Pembaruan informasi properti, fasilitas, dan jumlah ketersediaan kamar secara *real-time*.
   - **Hapus Kos Permanen (*Hard Delete*)**: Menghapus data kos dari katalog dengan dialog konfirmasi keamanan.

---

## ⚠️ Batasan Versi 1 (v0.1.0)

Berdasarkan *Product Requirements Document* ([PRD](docs/PRD.md)), rilis versi 0.1.0 difokuskan pada fungsionalitas inti (*core features*) pencarian dan pengelolaan properti kos. Berikut adalah batasan-batasan (*out-of-scope*) yang berlaku pada versi ini:

1. **Tanpa Pembayaran Online (*Payment Gateway*)**: Aplikasi tidak memproses transaksi pembayaran sewa secara digital. Kesepakatan dan transaksi keuangan dilakukan secara langsung antara pencari dan pemilik kos.
2. **Tanpa Fitur Chat In-App**: Tidak tersedia fitur obrolan pesan instan langsung di dalam aplikasi.
3. **Tanpa Integrasi Direct Action / Deep Link Otomatis**: Nomor kontak pemilik kos disajikan dalam bentuk teks yang dapat disalin (*selectable/copyable text*), bukan tombol panggilan telepon langsung atau tautan otomatis ke aplikasi pihak ketiga (seperti WhatsApp).
4. **Tanpa Ulasan (*Review*) dan Penilaian (*Rating*)**: Belum menyediakan fitur pemberian bintang/penilaian dan komentar ulasan kos dari pengguna.
5. **Tanpa Rekomendasi Berbasis AI**: Hasil katalog dan pencarian murni mengandalkan filter parameter dan kata kunci teks langsung dari basis data.
6. **Tanpa Verifikasi Identitas (KTP)**: Belum tersedia verifikasi dokumen legalitas atau identitas KTP bagi akun pemilik kos.
7. **Belum Mendukung Unggah Foto Kos**: Tampilan visual kos menggunakan representasi ikon bawaan dan placeholder grafis aplikasi, tanpa pengunggahan berkas gambar atau tautan URL media eksternal.
8. **Tanpa Peta Interaktif (Google Maps)**: Lokasi kos ditampilkan berbasis teks nama area dan alamat lengkap tanpa integrasi peta interaktif.
9. **Penghapusan Bersifat Permanen (*Hard Delete*)**: Belum ada fitur penyimpanan arsip (*draft*) atau pengarsipan sementara (*soft delete*). Penghapusan kos oleh pemilik langsung menghapus data dari basis data dengan konfirmasi keamanan.
10. **Tanpa Fitur Reset Password Mandiri**: Belum menyediakan alur pemulihan kata sandi (*forgot password*) otomatis via email.
11. **Mekanisme Katalog Load-All**: Seluruh data kos publik dimuat sekaligus (*load-all*). Mekanisme paginasi (*pagination*) atau *infinite scroll* belum diterapkan pada rilis v0.1.0.

---

## 🏗️ Arsitektur & Stack Teknologi

Aplikasi KosFinder dibangun menggunakan arsitektur berlapis searah (*layered unidirectional architecture*):
**Screen (UI Layer) ⇄ Provider (State Management) → Repository (Data Abstraction) → Supabase (BaaS)**

```
┌────────────────────────────────────────────────────────┐
│                   Screen / UI Layer                    │
│ (KosListScreen, KosDetailScreen, OwnerKosListScreen,  │
│       KosFormScreen, AuthScreen, AboutScreen)          │
└───────────────────────────┬────────────────────────────┘
                            │ Provider Listen / Consumer
                            ▼
┌────────────────────────────────────────────────────────┐
│             Provider Layer (State Management)          │
│   (KosListProvider, OwnerKosProvider, AuthProvider)    │
└───────────────────────────┬────────────────────────────┘
                            │ Abstraction Calls
                            ▼
┌────────────────────────────────────────────────────────┐
│                    Repository Layer                    │
│             (KosRepository, AuthRepository)            │
└───────────────────────────┬────────────────────────────┘
                            │ Supabase Client SDK
                            ▼
┌────────────────────────────────────────────────────────┐
│               Backend as a Service (BaaS)              │
│       Supabase (PostgreSQL with RLS & Supabase Auth)   │
└────────────────────────────────────────────────────────┘
```

### Stack Teknologi

- **Framework**: [Flutter](https://flutter.dev/) (SDK Dart ^3.6.0)
- **UI Design System**: Material Design 3 (Material 3 Theme)
- **State Management**: [Provider](https://pub.dev/packages/provider) (`ChangeNotifierProvider`, `MultiProvider`)
- **Backend as a Service (BaaS)**: [Supabase](https://supabase.com/) (`supabase_flutter`)
  - **Database**: PostgreSQL dengan Row Level Security (RLS)
  - **Autentikasi**: Supabase Auth (Email & Password)
- **Formatting & Localization**: [intl](https://pub.dev/packages/intl) (`NumberFormat.currency` untuk format Rupiah)
- **Testing**: `flutter_test`, Mocktail / mock repository suite

---

## 📁 Struktur Direktori Proyek

```
kosfinder/
├── android/                        # Konfigurasi platform Android
├── docs/                           # Dokumentasi arsitektur dan persyaratan
│   ├── ARCHITECTURE.md             # Dokumen spesifikasi arsitektur & navigasi
│   ├── PRD.md                      # Product Requirements Document
│   └── TASKS.md                    # Backlog pengerjaan 5 Vertical Slice (T01-T21)
├── lib/
│   ├── core/                       # Inti konfigurasi, utilitas, & tema
│   │   ├── config/
│   │   │   └── app_config.dart     # Pembacaan konfigurasi lingkungan compile-time
│   │   ├── theme/
│   │   │   └── app_theme.dart      # Tema Material 3 aplikasi
│   │   └── utils/
│   │       ├── currency_formatter.dart # Format mata uang Rupiah
│   │       └── validators.dart     # Validator input formulir kos
│   ├── data/                       # Lapisan data & integrasi Supabase
│   │   ├── models/
│   │   │   └── kos_model.dart      # Model data entitas Kos & serialisasi JSON
│   │   └── repositories/
│   │       ├── auth_repository.dart# Abstraksi Supabase Auth
│   │       └── kos_repository.dart # Abstraksi query & mutasi tabel kos
│   ├── domain/                     # Lapisan entitas bisnis & kriteria filter
│   │   └── entities/
│   │       └── filter_criteria.dart# Entitas filter pencarian kos
│   ├── presentation/               # Lapisan antarmuka pengguna (UI) & Provider
│   │   ├── providers/
│   │   │   ├── auth_provider.dart  # State manajemen autentikasi pemilik
│   │   │   ├── kos_list_provider.dart  # State manajemen katalog publik & filter
│   │   │   └── owner_kos_provider.dart # State manajemen kos milik pemilik
│   │   ├── screens/
│   │   │   ├── about_screen.dart   # Halaman identitas pengembang (NIM & Nama)
│   │   │   ├── auth_screen.dart    # Halaman Login & Registrasi pemilik
│   │   │   ├── kos_detail_screen.dart # Halaman detail properti kos & kontak
│   │   │   ├── kos_form_screen.dart# Formulir Tambah & Ubah properti kos
│   │   │   ├── kos_list_screen.dart# Halaman beranda katalog kos publik
│   │   │   └── owner_kos_list_screen.dart # Halaman kelola kos pemilik
│   │   └── widgets/
│   │       ├── facility_item_widget.dart # Item status fasilitas
│   │       ├── filter_modal.dart   # Bottom sheet penyaringan data kos
│   │       ├── kos_card.dart       # Komponen kartu ringkasan kos
│   │       └── search_bar_widget.dart # Komponen pencarian teks bebas
│   └── main.dart                   # Titik masuk utama aplikasi (Main Entry Point)
├── supabase/
│   └── migrations/
│       └── 001_init.sql            # Skrip DDL database, trigger, & kebijakan RLS
├── test/                           # Berkas pengujian otomatis (199 test)
│   ├── core/                       # Pengujian AppConfig & validator
│   ├── data/                       # Pengujian model JSON & repository
│   ├── domain/                     # Pengujian entitas filter
│   ├── presentation/               # Pengujian widget, provider, & navigasi
│   ├── security/                   # Pengujian kepatuhan keamanan RLS Supabase
│   └── widget_test.dart            # Pengujian widget dasar
├── .env.example                    # Contoh template environment variables
├── .gitignore                      # Berkas pengecualian Git (termasuk .env)
├── AGENTS.md                       # Aturan operasional pengerjaan & standar DoD
├── pubspec.yaml                    # Manajemen dependensi dan metadata proyek
└── README.md                       # Dokumentasi utama proyek
```

---

## 🗄️ Skema Database & Row Level Security (RLS) Supabase

Skrip migrasi database terletak pada [`supabase/migrations/001_init.sql`](supabase/migrations/001_init.sql).

### 1. Skema Tabel `public.kos`

| Kolom | Tipe Data | Batasan & Deskripsi |
| :--- | :--- | :--- |
| `id` | `UUID` | Primary Key, `DEFAULT gen_random_uuid()` |
| `owner_id` | `UUID` | Foreign Key ke `auth.users(id)` `ON DELETE CASCADE` |
| `name` | `VARCHAR(100)` | Nama kos (maksimal 100 karakter, wajib diisi) |
| `type` | `VARCHAR(10)` | Tipe kos: `CHECK (type IN ('putra', 'putri', 'campur'))` |
| `price_per_month` | `NUMERIC(12, 0)` | Harga bulanan: `CHECK (price_per_month >= 100000 AND price_per_month <= 50000000)` |
| `available_rooms` | `INTEGER` | Kamar tersedia: `CHECK (available_rooms >= 0)`, default `0` ("Penuh") |
| `area` | `VARCHAR(200)` | Nama area / kampus sekitar (maksimal 200 karakter) |
| `address` | `VARCHAR(200)` | Alamat lengkap properti (maksimal 200 karakter) |
| `description` | `VARCHAR(500)` | Deskripsi tambahan (maksimal 500 karakter, opsional) |
| `contact_number` | `VARCHAR(15)` | Kontak pemilik (format `08` / `+62`, 10–15 digit) |
| `facility_wifi` | `BOOLEAN` | Ketersediaan fasilitas WiFi (default `false`) |
| `facility_ac` | `BOOLEAN` | Ketersediaan fasilitas AC (default `false`) |
| `facility_inside_bathroom` | `BOOLEAN` | Ketersediaan Kamar Mandi Dalam (default `false`) |
| `facility_bed` | `BOOLEAN` | Ketersediaan Kasur (default `false`) |
| `facility_motorcycle_parking` | `BOOLEAN` | Ketersediaan Parkir Motor (default `false`) |
| `created_at` | `TIMESTAMPTZ` | Waktu data dibuat, default `now()` |
| `updated_at` | `TIMESTAMPTZ` | Waktu data diubah, otomatis via trigger `set_updated_at` |

### 2. Kebijakan Row Level Security (RLS)

Keamanan akses database ditegakkan langsung di level PostgreSQL engine menggunakan RLS Supabase:

```sql
ALTER TABLE public.kos ENABLE ROW LEVEL SECURITY;

-- 1. Akses Baca Publik (Semua pengguna / tamu tanpa login dapat melihat kos)
CREATE POLICY "Public users can view all kos"
ON public.kos FOR SELECT
USING (true);

-- 2. Tambah Kos (Hanya pemilik terautentikasi untuk properti miliknya)
CREATE POLICY "Authenticated owners can insert own kos"
ON public.kos FOR INSERT TO authenticated
WITH CHECK (auth.uid() = owner_id);

-- 3. Ubah Kos (Pemilik hanya dapat mengubah kos miliknya sendiri)
CREATE POLICY "Owners can update own kos"
ON public.kos FOR UPDATE TO authenticated
USING (auth.uid() = owner_id)
WITH CHECK (auth.uid() = owner_id);

-- 4. Hapus Kos (Pemilik hanya dapat menghapus kos miliknya sendiri)
CREATE POLICY "Owners can delete own kos"
ON public.kos FOR DELETE TO authenticated
USING (auth.uid() = owner_id);
```

---

## ⚙️ Panduan Konfigurasi & Menjalankan Aplikasi

### 1. Prasyarat
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (versi 3.29.x atau versi stabil terbaru).
- Akun [Supabase](https://supabase.com/) dengan project aktif yang telah menjalankan migrasi `001_init.sql`.

### 2. Pengaturan Variabel Lingkungan (`.env`)

Buat berkas `.env` pada direktori root proyek (berkas ini telah diabaikan oleh `.gitignore` sehingga aman dari kebocoran kredensial):

```env
SUPABASE_URL=https://your-project-id.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

> **PENTING**: Jangan pernah menggunakan `service_role` key pada aplikasi klien. Gunakan hanya `anon` (publishable) key.

### 3. Menjalankan Aplikasi Secara Lokal (Development)

Jalankan perintah `flutter run` dengan menginjeksi konfigurasi melalui `--dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project-id.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-supabase-anon-key
```

Atau jika menggunakan PowerShell di Windows:
```powershell
flutter run --dart-define=SUPABASE_URL="https://your-project-id.supabase.co" --dart-define=SUPABASE_ANON_KEY="your-supabase-anon-key"
```

### 4. Membangun APK Release

Untuk membuat berkas biner APK produksi:

```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://your-project-id.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-supabase-anon-key
```
Berkas APK akan berada di folder: `build/app/outputs/flutter-apk/app-release.apk`.

---

## 🧪 Pengujian Otomatis (Automated Testing)

KosFinder mengimplementasikan pengujian menyeluruh (*Unit Testing*, *Widget Testing*, *State Management Testing*, dan *Security RLS Verification*) dengan total **199 skenario pengujian otomatis** yang seluruhnya berstatus **PASSING (100%)**.

### Menjalankan Seluruh Pengujian

```bash
flutter test
```

### Memeriksa Kualitas dan Lint Kode

```bash
flutter analyze
```
> Menghasilkan status **"No issues found!"** bebas dari error, warning, dan linting issues.

### Cakupan Pengujian:
- **Core & Util Tests**: Pengujian `AppConfig`, pemformatan mata uang Rupiah, dan validasi formulir kos (`validators_test.dart`).
- **Data & Model Tests**: Pengujian serialisasi & deserialisasi JSON model `Kos`, penanganan default value, dan isolasi abstraksi `KosRepository` serta `AuthRepository`.
- **Domain Tests**: Pengujian logika penyaringan filter kombinasi (harga, tipe, dan fasilitas).
- **Presentation Tests**: Pengujian UI seluruh layar, modal bottom sheet, form interaktif (mode create & edit), transisi navigasi, dan dialog konfirmasi hapus permanen.
- **Security & RLS Tests**: Verifikasi simulasi kebijakan Row Level Security Supabase (isolasi data antar pemilik dan perlindungan operasi modifikasi data).

---

## 🚀 Ringkasan Penyelesaian 5 Vertical Slice (T01 - T21)

Pengembangan KosFinder diselesaikan secara bertahap melalui 5 *Vertical Slices* (21 Tasks) sesuai dengan standar `AGENTS.md` dan `docs/TASKS.md`:

| Vertical Slice | Cakupan Task | Deskripsi & Hasil Implementasi | Status |
| :--- | :--- | :--- | :---: |
| **Slice 1: Fondasi & Identitas** | **T01 – T05** | Inisialisasi dependensi, konfigurasi `--dart-define`, tema Material 3, model `Kos`, integrasi awal Supabase, dan layar `AboutScreen` yang menampilkan identitas **NIM: 2415051090** dan **Nama: I Ketut Bagus Brihaspati**. | ✅ Selesai |
| **Slice 2: Katalog & Pencarian** | **T06 – T08** | Implementasi `KosCard` dengan format Rupiah, `KosListProvider` dengan mekanisme *load-all* data publik, penanganan *error/empty/loading state*, dan pencarian teks bebas (*case-insensitive*) nama, area, serta alamat. | ✅ Selesai |
| **Slice 3: Penyaringan & Detail** | **T09 – T12** | Logika filter kombinasi multi-kriteria (`FilterCriteria`), lembar filter interaktif (`FilterModal`), layar `KosDetailScreen` lengkap dengan status 5 fasilitas dan teks kontak yang dapat disalin (*SelectableText*). | ✅ Selesai |
| **Slice 4: Autentikasi & Kepemilikan** | **T13 – T16** | Abstraksi `AuthRepository` & `AuthProvider` berbasis Supabase Auth, antarmuka `AuthScreen` (Login & Registrasi), `OwnerKosProvider`, dan layar manajemen kos pemilik (`OwnerKosListScreen`). | ✅ Selesai |
| **Slice 5: CRUD Pemilik & Keamanan RLS** | **T17 – T21** | Kelas validasi formulir `KosFormValidator`, layar formulir `KosFormScreen` untuk mode Tambah (Create) dan Ubah (Edit) ketersediaan kamar, aksi Hapus Permanen (*Hard Delete*) dengan dialog konfirmasi, serta suite pengujian otomatis keamanan kebijakan RLS Supabase (`rls_policies_test.dart`). | ✅ Selesai |

---

## 📄 Lisensi & Hak Cipta

Proyek KosFinder dikembangkan oleh **I Ketut Bagus Brihaspati (NIM: 2415051090)** sebagai bagian dari pemenuhan tugas praktikum pemrograman mobile. Seluruh hak cipta dilindungi.
