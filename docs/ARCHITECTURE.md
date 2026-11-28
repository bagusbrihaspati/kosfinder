# Arsitektur Aplikasi KosFinder

Dokumen ini mendefinisikan arsitektur sistem, struktur komponen, rencana database, konfigurasi, dan alur rilis aplikasi **KosFinder v1.0** sesuai dengan `docs/PRD.md` dan aturan `AGENTS.md`.

---

## 1. Komponen Aplikasi & Pola Arsitektur

KosFinder menggunakan pola berlapis searah: **Screen (UI) → Provider (State) → Repository (Data Abstraction) → Supabase (BaaS)**. Pendekatan ini menjaga pemisahan tanggung jawab (*separation of concerns*) dan memudahkan pengujian.

```
[Screen / UI Layer]  <--->  [Provider (ChangeNotifier)]
                                    │
                                    ▼
                         [Repository Layer]
                                    │
                                    ▼
                     [Supabase Client (Auth & DB)]
```

### Tugas Komponen & Pemetaan User Story

| Lapisan | Komponen | Tanggung Jawab & Tugas | Story Terkait |
| :--- | :--- | :--- | :--- |
| **Screen (UI)** | `KosListScreen` | Menampilkan katalog kos publik (*load-all*), kolom pencarian, tombol filter, error/empty state, dan navigasi ke auth & about. | US01, US02, US03 |
| | `KosDetailScreen` | Menampilkan detail lengkap kos, status 5 fasilitas, status ketersediaan/Penuh, dan teks kontak yang dapat disalin. | US01 |
| | `FilterModal` | Bottom sheet penyaringan tipe kos, batas harga maksimal, dan 5 checklist fasilitas. | US03 |
| | `AuthScreen` | Formulir login dan registrasi email/password bagi pemilik kos. | US04 |
| | `OwnerKosListScreen` | Daftar kos milik pemilik yang login, tombol tambah kos (FAB), aksi ubah, aksi hapus, dan tombol logout. | US04, US05, US06, US07 |
| | `KosFormScreen` | Formulir input tambah dan edit data kos dengan validasi panjang teks, rentang harga, dan format kontak. | US05, US06 |
| | `AboutScreen` | Menampilkan informasi identitas pengembang aplikasi (NIM: 2415051090, Nama: I Ketut Bagus Brihaspati). | Dokumen AGENTS.md |
| **Provider (State)** | `KosListProvider` | Mengelola *in-memory state* katalog publik: list kos, search keyword, filter state, status loading/error, dan logika filter lokal. | US01, US02, US03 |
| | `AuthProvider` | Mengelola state sesi login (`User?`), proses autentikasi (login, register, logout), dan notifikasi perubahan status auth. | US04 |
| | `OwnerKosProvider` | Mengelola state kos milik user login: daftar kos saya, operasi create, update, delete, dan status aksi. | US05, US06, US07 |
| **Repository (Data)** | `KosRepository` | Abstraksi query database: `getAllKos()`, `getOwnerKos(ownerId)`, `createKos(data)`, `updateKos(id, data)`, `deleteKos(id)`. | US01, US02, US03, US05, US06, US07 |
| | `AuthRepository` | Abstraksi Supabase Auth: `signIn(email, pass)`, `signUp(email, pass)`, `signOut()`, dan stream status pengguna. | US04 |
| **Supabase** | `Supabase Auth` | Layanan registrasi & login kredensial berbasis email & password yang aman. | US04 |
| | `Supabase Database` | Database PostgreSQL dengan aturan Row Level Security (RLS) untuk isolasi data antar pemilik. | US01 s.d. US07 |

---

## 2. Daftar Layar & Alur Navigasi

### Alur Navigasi

```
[KosListScreen (Home Publik)]
  ├── (Tap Kartu Kos)  ──────────────────────────► [KosDetailScreen]
  ├── (Tap Tombol Filter) ────────────────────────► [FilterModal (Bottom Sheet)]
  ├── (Tap Info / About) ─────────────────────────► [AboutScreen]
  └── (Tap Kelola Kos / Login) ───────────────────► [AuthScreen] (Jika belum login)
                                                          │ (Login / Register sukses)
                                                          ▼
                                                  [OwnerKosListScreen] ◄──┐ (Selesai simpan)
                                                    ├── (Tap Tambah) ────┴──► [KosFormScreen (Create)]
                                                    ├── (Tap Ubah) ──────┴──► [KosFormScreen (Edit)]
                                                    ├── (Tap Hapus) ────────► [Dialog Konfirmasi]
                                                    └── (Tap Logout) ───────► Kembali ke KosListScreen
```

1. **Jalur Publik**: Pengguna masuk ke `KosListScreen` tanpa autentikasi, membuka `KosDetailScreen` untuk melihat kontak/fasilitas, atau membuka `FilterModal` untuk menyaring data.
2. **Jalur Pemilik**: Dari `KosListScreen`, ikon akun mengarahkan ke `AuthScreen` jika belum login, atau langsung ke `OwnerKosListScreen` jika sesi aktif.
3. **Jalur CRUD**: Dari `OwnerKosListScreen`, pemilik dapat menambah kos via `KosFormScreen`, mengubah kos miliknya, atau menghapus permanen via dialog konfirmasi.

---

## 3. Rencana Database & Aturan Akses (RLS)

### Tabel: `kos`

| Kolom | Tipe Data | Keterangan & Batasan |
| :--- | :--- | :--- |
| `id` | `UUID PRIMARY KEY DEFAULT gen_random_uuid()` | Pengenal unik kos |
| `owner_id` | `UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE` | Relasi ke akun pemilik di Supabase Auth (*one-to-many*) |
| `name` | `VARCHAR(100) NOT NULL` | Nama properti kos (maks 100 karakter) |
| `type` | `VARCHAR(10) NOT NULL CHECK (type IN ('putra', 'putri', 'campur'))` | Tipe kos |
| `price_per_month`| `NUMERIC(12, 0) NOT NULL CHECK (price_per_month >= 100000 AND price_per_month <= 50000000)` | Harga bulanan bertipe angka (Rp100.000 s.d. Rp50.000.000) |
| `available_rooms`| `INTEGER NOT NULL DEFAULT 0 CHECK (available_rooms >= 0)` | Jumlah kamar tersedia (0 = otomatis status "Penuh") |
| `area` | `VARCHAR(200) NOT NULL` | Nama area/kampus (maks 200 karakter) |
| `address` | `VARCHAR(200) NOT NULL` | Alamat lengkap kos (maks 200 karakter) |
| `description` | `VARCHAR(500) NULL` | Deskripsi kos (maks 500 karakter) |
| `contact_number` | `VARCHAR(15) NOT NULL` | Nomor kontak pemilik (format `08` / `+62`, 10–15 digit) |
| `facility_wifi` | `BOOLEAN NOT NULL DEFAULT FALSE` | Fasilitas: WiFi |
| `facility_ac` | `BOOLEAN NOT NULL DEFAULT FALSE` | Fasilitas: AC |
| `facility_inside_bathroom` | `BOOLEAN NOT NULL DEFAULT FALSE` | Fasilitas: Kamar Mandi Dalam |
| `facility_bed` | `BOOLEAN NOT NULL DEFAULT FALSE` | Fasilitas: Kasur |
| `facility_motorcycle_parking`| `BOOLEAN NOT NULL DEFAULT FALSE` | Fasilitas: Parkir Motor |
| `created_at` | `TIMESTAMPTZ NOT NULL DEFAULT now()` | Waktu data dibuat |
| `updated_at` | `TIMESTAMPTZ NOT NULL DEFAULT now()` | Waktu pembaruan data terakhir |

### Relasi
- `kos.owner_id` berelasi banyak-ke-satu (*many-to-one*) dengan `auth.users.id`. Setiap pemilik dapat mengelola lebih dari satu unit kos.

### Aturan Hak Akses (Row Level Security / RLS)

| Aksi | Siapa yang Boleh | Kondisi Kebijakan (Policy Condition) | Story |
| :--- | :--- | :--- | :--- |
| **SELECT** (Melihat) | Publik (Anonim & Authenticated) | `true` (semua orang dapat melihat seluruh data kos) | US01, US02, US03 |
| **INSERT** (Menambah) | Pemilik Terautentikasi | `auth.uid() = owner_id` | US05 |
| **UPDATE** (Mengubah) | Pemilik Terautentikasi | `auth.uid() = owner_id` (hanya baris milik sendiri) | US06 |
| **DELETE** (Menghapus) | Pemilik Terautentikasi | `auth.uid() = owner_id` (hanya baris milik sendiri) | US07 |

---

## 4. Cara Konfigurasi Lingkungan (`--dart-define`)

Kredensial backend **wajib** diinjeksikan saat waktu kompilasi (*compile-time*) menggunakan `--dart-define` dan tidak boleh di-hardcode ke dalam repositori.

### Implementasi Dart
```dart
class AppConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
}
```

### Menjalankan Aplikasi (Development)
```bash
flutter run --dart-define=SUPABASE_URL=https://xyzcompany.supabase.co --dart-define=SUPABASE_ANON_KEY=eyJhbGci...
```

---

## 5. Cara Rilis Aplikasi (APK & GitHub Release)

### 5.1 Build APK Release
Jalankan perintah pembuatan berkas APK Android yang telah dioptimasi dengan menyertakan *dart-define*:
```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://xyzcompany.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJhbGci...
```
Berkas keluaran berada pada: `build/app/outputs/flutter-apk/app-release.apk`.

### 5.2 GitHub Release
1. Buat tag git rilis baru sesuai versi di `pubspec.yaml`:
   ```bash
   git tag -a v1.0.0 -m "Release KosFinder v1.0.0"
   git push origin v1.0.0
   ```
2. Buka menu **Releases** di GitHub repository → **Draft a new release**.
3. Pilih tag `v1.0.0`, beri judul rilis, sertakan catatan perubahan (release notes), dan unggah berkas biner `app-release.apk`.
4. Publikasikan rilis (*Publish Release*).

---

## 6. Daftar Package & Kebutuhan Story

Sesuai aturan `AGENTS.md` (solusi paling sederhana / *Keep It Simple* tanpa dependensi berlebih):

| Package | Alasan Kebutuhan | Story Terkait |
| :--- | :--- | :--- |
| `supabase_flutter` | SDK resmi Supabase untuk otentikasi akun pemilik, query database dengan RLS, serta manajemen sesi login. | US01 s.d. US07 |
| `provider` | State management standar aplikasi untuk memisahkan data reaktif dengan UI sesuai arsitektur proyek. | US01 s.d. US07 |
| `intl` | Memformat angka harga bulanan menjadi representasi Rupiah resmi (`Rp1.500.000`) pada antarmuka. | US01, US03, US05, US06 |
