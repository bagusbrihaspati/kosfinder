# Daftar Task Pengembangan KosFinder (TASKS.md)

Dokumen ini berisi rincian seluruh tugas (*backlog*) pengembangan aplikasi **KosFinder v1.0** yang diorganisasikan berdasarkan **irisan vertikal (vertical slices)** sesuai dengan `docs/PRD.md`, `docs/ARCHITECTURE.md`, dan panduan `AGENTS.md`.

---

## Aturan Pelaksanaan Task (Berdasarkan AGENTS.md)
1. **Satu Task per Permintaan**: Kerjakan tepat satu task dalam satu permintaan/instruksi.
2. **Batasan Modifikasi Kode**: Maksimal perubahan per task diperkirakan ~150 baris kode agar mudah ditinjau dan terisolasi dengan aman.
3. **Format Pesan Git Commit**: Wajib menyertakan ID task secara eksplisit, contoh: `feat(T01): inisialisasi dependensi dan tema aplikasi` atau `test(T04): uji widget halaman about`.
4. **Definition of Done (DoD)**:
   - `flutter analyze` bersih (tanpa *error* maupun *warning/lint*).
   - `flutter test` lulus tanpa kegagalan.
   - Terverifikasi pada antarmuka/simulator secara fungsional.

---

## Ringkasan Irisan Vertikal (Vertical Slices)

| Slice | Fokus Utama | Task ID | Cakupan Story |
| :--- | :--- | :--- | :--- |
| **Slice 1** | Kerangka aplikasi, navigasi dasar, halaman About (2415051090 - I Ketut Bagus Brihaspati), dan koneksi Supabase (tes daftar kos awal) | T01 – T05 | Dokumen AGENTS.md, US01 (fondasi) |
| **Slice 2** | Katalog daftar kos publik (load-all) dan pencarian kata kunci/area | T06 – T08 | US01, US02 |
| **Slice 3** | Penyaringan (filter harga, tipe, fasilitas) dan halaman detail kos | T09 – T12 | US01, US03 |
| **Slice 4** | Autentikasi pemilik (register, login, logout) dan daftar kos milik sendiri | T13 – T16 | US04, US05 (read), US06 (read), US07 (read) |
| **Slice 5** | Tambah, ubah, hapus kos milik sendiri beserta pengujian Row Level Security (RLS) | T17 – T21 | US05, US06, US07, NFR-1 |

---

## Rincian Task

### Slice 1: Kerangka Aplikasi, Navigasi Dasar, Halaman About, & Koneksi Supabase

#### T01: Konfigurasi Dependensi Proyek, Konfigurasi Lingkungan, dan Tema Aplikasi
- **Story Terkait**: Fondasi Arsitektur (Bagian 4 ARCHITECTURE.md & AGENTS.md)
- **Deskripsi**: Menambahkan dependensi resmi yang disetujui (`supabase_flutter`, `provider`, `intl`) ke `pubspec.yaml`, membuat kelas `AppConfig` untuk membaca variabel `--dart-define` (`SUPABASE_URL`, `SUPABASE_ANON_KEY`), serta menyiapkan tema dasar Material 3 aplikasi.
- **File yang Disentuh**:
  - `pubspec.yaml`
  - `lib/core/config/app_config.dart`
  - `lib/core/theme/app_theme.dart`
- **Perkiraan Baris Berubah**: ~90 baris
- **Cara Memverifikasi**:
  - Jalankan `flutter pub get`.
  - Jalankan `flutter analyze` untuk memastikan tidak ada lint error.
  - Buat unit test pada `test/core/app_config_test.dart` untuk memastikan pembacaan konfigurasi berjalan dengan benar.

#### T02: Model Entitas Kos dan Serialisasi JSON
- **Story Terkait**: US01, Fondasi Data (Bagian 3 ARCHITECTURE.md)
- **Deskripsi**: Membuat model data immutable `Kos` dengan seluruh atribut sesuai skema tabel `kos` di database Supabase (termasuk status fasilitas, tipe kos, harga bulanan, ketersediaan kamar, dan kontak), serta fungsi `fromJson` dan `toJson`.
- **File yang Disentuh**:
  - `lib/data/models/kos_model.dart`
  - `test/data/models/kos_model_test.dart`
- **Perkiraan Baris Berubah**: ~130 baris
- **Cara Memverifikasi**:
  - Jalankan `flutter test test/data/models/kos_model_test.dart` untuk menguji parsing JSON valid, parsing nilai default ketersediaan kamar, dan serialisasi data.
  - Jalankan `flutter analyze`.

#### T03: Abstraksi Repository dan Klien Supabase untuk Fetch Awal
- **Story Terkait**: US01 (Koneksi Supabase), NFR-2
- **Deskripsi**: Membuat kelas `KosRepository` yang mengimplementasikan pemanggilan query SELECT ke tabel `kos` Supabase menggunakan `SupabaseClient` (`getAllKos`), serta penanganan error dasar saat terjadi kegagalan jaringan.
- **File yang Disentuh**:
  - `lib/data/repositories/kos_repository.dart`
  - `test/data/repositories/kos_repository_test.dart`
- **Perkiraan Baris Berubah**: ~110 baris
- **Cara Memverifikasi**:
  - Jalankan unit test `kos_repository_test.dart` (dengan mock Supabase client) untuk memvalidasi pemanggilan data berhasil dan penanganan error ketika jaringan gagal.
  - Jalankan `flutter analyze`.

#### T04: Halaman About Pengembang (NIM & Nama)
- **Story Terkait**: Dokumen AGENTS.md (Bagian 7)
- **Deskripsi**: Membuat layar `AboutScreen` yang secara wajib menampilkan identitas pengembang aplikasi: NIM `2415051090` dan Nama `I Ketut Bagus Brihaspati`, versi aplikasi, serta deskripsi singkat KosFinder.
- **File yang Disentuh**:
  - `lib/presentation/screens/about_screen.dart`
  - `test/presentation/screens/about_screen_test.dart`
- **Perkiraan Baris Berubah**: ~80 baris
- **Cara Memverifikasi**:
  - Jalankan widget test `about_screen_test.dart` yang memverifikasi keberadaan teks `2415051090` dan `I Ketut Bagus Brihaspati`.
  - Jalankan `flutter analyze`.

#### T05: Kerangka Navigasi Aplikasi dan Pengujian Koneksi Awal
- **Story Terkait**: US01, Dokumen AGENTS.md
- **Deskripsi**: Mengonfigurasi `main.dart` untuk inisialisasi Supabase, membungkus aplikasi dengan Provider dasar, mengatur rute navigasi, dan membuat shell tampilan utama dengan AppBar yang memiliki aksi navigasi ke `AboutScreen` serta indikator tes koneksi database awal.
- **File yang Disentuh**:
  - `lib/main.dart`
  - `lib/presentation/screens/kos_list_screen.dart` (shell awal)
  - `test/widget_test.dart`
- **Perkiraan Baris Berubah**: ~120 baris
- **Cara Memverifikasi**:
  - Jalankan `flutter test`.
  - Jalankan aplikasi (`flutter run`) dengan parameter `--dart-define` dan pastikan navigasi ke halaman About berfungsi serta menampilkan identitas pengembang.
  - Jalankan `flutter analyze`.

---

### Slice 2: Daftar Kos & Pencarian Area (Alur Utama Pencari)

#### T06: Komponen UI Kartu Kos (KosCard) & Format Rupiah
- **Story Terkait**: US01-AC1
- **Deskripsi**: Membuat widget `KosCard` untuk menampilkan ringkasan data kos: nama kos, tipe (putra/putri/campur), area, harga bulanan dalam format Rupiah menggunakan `NumberFormat.currency` dari `intl`, dan penanda badge kamar tersedia / label status "Penuh" jika `available_rooms == 0`.
- **File yang Disentuh**:
  - `lib/presentation/widgets/kos_card.dart`
  - `lib/core/utils/currency_formatter.dart`
  - `test/presentation/widgets/kos_card_test.dart`
- **Perkiraan Baris Berubah**: ~110 baris
- **Cara Memverifikasi**:
  - Jalankan widget test `kos_card_test.dart` untuk menguji kondisi normal (kamar > 0) dan kondisi kamar = 0 (memastikan label "Penuh" muncul).
  - Jalankan `flutter analyze`.

#### T07: State Management Katalog Kos Publik (Load-All, Loading, Empty, Error)
- **Story Terkait**: US01-AC1, US01-AC3, US01-AC4
- **Deskripsi**: Membuat `KosListProvider` yang mengelola siklus state katalog kos (loading, loaded, empty, error), fungsi `fetchAllKos()` dengan mekanisme load-all, tombol Coba Lagi (*Retry*) saat koneksi terputus, dan integrasi penuh pada `KosListScreen`.
- **File yang Disentuh**:
  - `lib/presentation/providers/kos_list_provider.dart`
  - `lib/presentation/screens/kos_list_screen.dart`
  - `test/presentation/providers/kos_list_provider_test.dart`
- **Perkiraan Baris Berubah**: ~140 baris
- **Cara Memverifikasi**:
  - Jalankan unit test `kos_list_provider_test.dart` untuk menguji skenario sukses load-all, skenario data kosong, dan skenario error koneksi jaringan.
  - Uji di emulator: matikan koneksi untuk memeriksa tampilan error dan tombol Coba Lagi.
  - Jalankan `flutter analyze`.

#### T08: Kolom Pencarian Teks Bebas (Nama, Area, Alamat)
- **Story Terkait**: US02-AC1, US02-AC2
- **Deskripsi**: Menambahkan kolom pencarian teks di bagian atas `KosListScreen` dan logika filter pencarian *case-insensitive* pada `KosListProvider` yang mencocokkan kata kunci terhadap `name`, `area`, atau `address`. Menampilkan empty state jika hasil pencarian tidak ditemukan.
- **File yang Disentuh**:
  - `lib/presentation/widgets/search_bar_widget.dart`
  - `lib/presentation/providers/kos_list_provider.dart`
  - `lib/presentation/screens/kos_list_screen.dart`
  - `test/presentation/screens/search_test.dart`
- **Perkiraan Baris Berubah**: ~130 baris
- **Cara Memverifikasi**:
  - Jalankan widget test `search_test.dart` untuk verifikasi pencarian huruf besar/kecil (misal "pogung" cocok dengan "Pogung") dan kata kunci yang tidak ditemukan menampilkan pesan "Tidak ada kos yang cocok".
  - Jalankan `flutter analyze`.

---

### Slice 3: Filter Harga/Fasilitas/Tipe & Halaman Detail Kos

#### T09: Logika Penyaringan Filter pada State Provider
- **Story Terkait**: US03-AC1, US03-AC2
- **Deskripsi**: Menambahkan struktur state filter (`FilterCriteria`: tipe kos, harga maksimal, 5 fasilitas) pada `KosListProvider` dan metode filter lokal dengan logika AND (hanya kos yang memenuhi semua kriteria terpilih yang ditampilkan). Menyediakan fungsi reset filter.
- **File yang Disentuh**:
  - `lib/domain/entities/filter_criteria.dart`
  - `lib/presentation/providers/kos_list_provider.dart`
  - `test/domain/filter_criteria_test.dart`
- **Perkiraan Baris Berubah**: ~120 baris
- **Cara Memverifikasi**:
  - Jalankan unit test `filter_criteria_test.dart` untuk menguji kombinasi filter tipe + harga + checklist fasilitas.
  - Jalankan `flutter analyze`.

#### T10: Komponen UI Lembar Penyaringan (FilterModal Bottom Sheet)
- **Story Terkait**: US03-AC1, US03-AC2
- **Deskripsi**: Membuat widget bottom sheet `FilterModal` yang berisi pilihan chips tipe kos (Semua, Putra, Putri, Campur), slider/input batas harga maksimal, checklist 5 fasilitas tetap (WiFi, AC, Kamar Mandi Dalam, Kasur, Parkir Motor), tombol "Terapkan Filter", dan tombol "Reset Filter".
- **File yang Disentuh**:
  - `lib/presentation/widgets/filter_modal.dart`
  - `lib/presentation/screens/kos_list_screen.dart`
  - `test/presentation/widgets/filter_modal_test.dart`
- **Perkiraan Baris Berubah**: ~140 baris
- **Cara Memverifikasi**:
  - Jalankan widget test `filter_modal_test.dart` untuk memastikan interaksi pemilihan tipe, harga, dan centang fasilitas memperbarui kriteria filter.
  - Jalankan `flutter analyze`.

#### T11: Layar Detail Kos (KosDetailScreen) & Kontak Copyable
- **Story Terkait**: US01-AC2, NFR-3
- **Deskripsi**: Membuat layar `KosDetailScreen` untuk menampilkan informasi lengkap properti kos: nama, tipe, alamat lengkap, deskripsi, harga bulanan, ketersediaan kamar, grid 5 fasilitas dengan status aktif/tidak, serta nomor kontak pemilik menggunakan `SelectableText` agar mudah disalin.
- **File yang Disentuh**:
  - `lib/presentation/screens/kos_detail_screen.dart`
  - `lib/presentation/widgets/facility_item_widget.dart`
  - `test/presentation/screens/kos_detail_screen_test.dart`
- **Perkiraan Baris Berubah**: ~140 baris
- **Cara Memverifikasi**:
  - Jalankan widget test `kos_detail_screen_test.dart` untuk memverifikasi seluruh komponen detail ditampilkan dan widget kontak berupa `SelectableText`.
  - Jalankan `flutter analyze`.

#### T12: Integrasi Navigasi Detail Kos dan Penanganan Kosong
- **Story Terkait**: US01-AC2, US03-AC2
- **Deskripsi**: Menghubungkan ketukan kartu pada `KosCard` di `KosListScreen` untuk bernavigasi ke `KosDetailScreen` dengan membawa objek `Kos`, serta menyempurnakan tampilan state kosong saat filter tidak menghasilkan data (dengan tombol reset filter langsung).
- **File yang Disentuh**:
  - `lib/presentation/screens/kos_list_screen.dart`
  - `lib/presentation/widgets/kos_card.dart`
  - `test/presentation/navigation_test.dart`
- **Perkiraan Baris Berubah**: ~80 baris
- **Cara Memverifikasi**:
  - Jalankan widget test `navigation_test.dart` untuk memastikan tap pada kartu membuka detail dengan data yang sesuai.
  - Jalankan `flutter analyze`.

---

### Slice 4: Autentikasi Pemilik & Daftar Kos Milik Sendiri

#### T13: AuthRepository dan AuthProvider (Supabase Auth)
- **Story Terkait**: US04-AC1, US04-AC2
- **Deskripsi**: Membuat `AuthRepository` untuk abstraksi `signUp`, `signIn`, `signOut`, dan stream status sesi Supabase Auth, serta membuat `AuthProvider` untuk mengelola state pengguna (`currentUser`, status login, pesan error jaringan/kredensial).
- **File yang Disentuh**:
  - `lib/data/repositories/auth_repository.dart`
  - `lib/presentation/providers/auth_provider.dart`
  - `test/presentation/providers/auth_provider_test.dart`
- **Perkiraan Baris Berubah**: ~130 baris
- **Cara Memverifikasi**:
  - Jalankan unit test `auth_provider_test.dart` dengan mock AuthRepository untuk skenario login berhasil, gagal login (kredensial salah / jaringan putus), dan logout.
  - Jalankan `flutter analyze`.

#### T14: Layar Autentikasi Pemilik (AuthScreen: Login & Register)
- **Story Terkait**: US04-AC1, US04-AC2
- **Deskripsi**: Membuat `AuthScreen` dengan antarmuka peralihan tab (Masuk / Daftar), validasi email format standar dan password minimal 6 karakter, tombol aksi dengan indikator loading, serta pesan kesalahan jaringan/autentikasi yang ramah.
- **File yang Disentuh**:
  - `lib/presentation/screens/auth_screen.dart`
  - `test/presentation/screens/auth_screen_test.dart`
- **Perkiraan Baris Berubah**: ~140 baris
- **Cara Memverifikasi**:
  - Jalankan widget test `auth_screen_test.dart` untuk menguji validasi form password < 6 karakter, form email tidak valid, dan transisi tab login/register.
  - Jalankan `flutter analyze`.

#### T15: Provider Kos Milik Pemilik (OwnerKosProvider) & Query Owner
- **Story Terkait**: US04, US05 (fondasi daftar kos pemilik)
- **Deskripsi**: Menambahkan metode `getKosByOwner(String ownerId)` pada `KosRepository` dan membuat `OwnerKosProvider` untuk mengelola pemuatan daftar kos khusus milik pemilik yang sedang aktif login.
- **File yang Disentuh**:
  - `lib/data/repositories/kos_repository.dart`
  - `lib/presentation/providers/owner_kos_provider.dart`
  - `test/presentation/providers/owner_kos_provider_test.dart`
- **Perkiraan Baris Berubah**: ~120 baris
- **Cara Memverifikasi**:
  - Jalankan unit test `owner_kos_provider_test.dart` untuk memastikan hanya data dengan `owner_id` terkait yang dimuat ke dalam state.
  - Jalankan `flutter analyze`.

#### T16: Layar Kelola Kos Pemilik (OwnerKosListScreen) & Navigasi
- **Story Terkait**: US04-AC1, US05, US06, US07
- **Deskripsi**: Membuat `OwnerKosListScreen` yang menampilkan daftar kos milik pengguna yang sedang login, tombol Tambah Properti (FAB), tombol Logout di AppBar, indikator empty state jika belum ada kos yang didaftarkan, dan aksi menuju edit/hapus. Mengintegrasikan navigasi dari icon akun di `KosListScreen`.
- **File yang Disentuh**:
  - `lib/presentation/screens/owner_kos_list_screen.dart`
  - `lib/presentation/screens/kos_list_screen.dart`
  - `test/presentation/screens/owner_kos_list_screen_test.dart`
- **Perkiraan Baris Berubah**: ~140 baris
- **Cara Memverifikasi**:
  - Jalankan widget test `owner_kos_list_screen_test.dart` untuk memverifikasi tampilan kartu kos milik sendiri dan keberadaan tombol tambah serta logout.
  - Jalankan `flutter analyze`.

---

### Slice 5: Tambah, Ubah, Hapus Kos Milik Sendiri & Pengujian RLS

#### T17: Validator Input Form Properti Kos
- **Story Terkait**: US05-AC1, NFR-3
- **Deskripsi**: Membuat kelas utilitas validasi input `KosFormValidator` yang memvalidasi aturan bisnis: nama (1-100 karakter), area & alamat (1-200 karakter), deskripsi (maks 500 karakter), harga bulanan (Rp100.000 - Rp50.000.000), ketersediaan kamar (integer >= 0), dan kontak (08/+62, 10-15 digit angka).
- **File yang Disentuh**:
  - `lib/core/utils/validators.dart`
  - `test/core/validators_test.dart`
- **Perkiraan Baris Berubah**: ~110 baris
- **Cara Memverifikasi**:
  - Jalankan unit test `validators_test.dart` yang menguji batas nilai minimum, maksimum, teks kosong, dan format nomor kontak tidak valid.
  - Jalankan `flutter analyze`.

#### T18: Layar Formulir Tambah Kos (KosFormScreen - Mode Create)
- **Story Terkait**: US05-AC1, US05-AC2
- **Deskripsi**: Membuat `KosFormScreen` untuk mode penambahan kos baru: field nama, pilihan tipe kos, input harga, input kamar tersedia, area, alamat, deskripsi, nomor kontak, checklist 5 fasilitas, tombol simpan dengan integrasi ke `KosRepository.createKos` via `OwnerKosProvider`, serta pesan validasi visual.
- **File yang Disentuh**:
  - `lib/presentation/screens/kos_form_screen.dart`
  - `lib/data/repositories/kos_repository.dart`
  - `lib/presentation/providers/owner_kos_provider.dart`
  - `test/presentation/screens/kos_form_create_test.dart`
- **Perkiraan Baris Berubah**: ~150 baris
- **Cara Memverifikasi**:
  - Jalankan widget test `kos_form_create_test.dart` untuk verifikasi munculnya pesan error ketika field wajib kosong dan keberhasilan submit form valid.
  - Jalankan `flutter analyze`.

#### T19: Formulir Ubah Kos (KosFormScreen - Mode Edit & Status Kamar)
- **Story Terkait**: US06-AC1, US06-AC3
- **Deskripsi**: Memperluas `KosFormScreen` agar mendukung mode Edit dengan mengisi data awal dari kos terpilih, mengeksekusi `KosRepository.updateKos`, dan menguji khusus perubahan kamar menjadi `0` yang langsung mengubah label kos menjadi "Penuh". Penanganan notifikasi gagal update saat jaringan terputus.
- **File yang Disentuh**:
  - `lib/presentation/screens/kos_form_screen.dart`
  - `lib/data/repositories/kos_repository.dart`
  - `test/presentation/screens/kos_form_edit_test.dart`
- **Perkiraan Baris Berubah**: ~130 baris
- **Cara Memverifikasi**:
  - Jalankan widget test `kos_form_edit_test.dart` yang menguji perubahan jumlah kamar menjadi 0 dan pembaruan data berhasil.
  - Jalankan `flutter analyze`.

#### T20: Aksi Hapus Kos Permanen (Hard Delete) dengan Dialog Konfirmasi
- **Story Terkait**: US07-AC1
- **Deskripsi**: Menambahkan aksi hapus pada item kos di `OwnerKosListScreen` yang memunculkan dialog konfirmasi persetujuan hapus permanen, memanggil `KosRepository.deleteKos`, serta memperbarui state `OwnerKosProvider` dan `KosListProvider`.
- **File yang Disentuh**:
  - `lib/presentation/screens/owner_kos_list_screen.dart`
  - `lib/data/repositories/kos_repository.dart`
  - `lib/presentation/providers/owner_kos_provider.dart`
  - `test/presentation/screens/delete_kos_test.dart`
- **Perkiraan Baris Berubah**: ~110 baris
- **Cara Memverifikasi**:
  - Jalankan widget test `delete_kos_test.dart` untuk memverifikasi dialog konfirmasi muncul saat tombol hapus ditekan dan fungsi delete terpanggil saat dikonfirmasi.
  - Jalankan `flutter analyze`.

#### T21: Pengujian Otomatis Kebijakan Row Level Security (RLS) Supabase
- **Story Terkait**: US06-AC2, US07-AC2, NFR-1
- **Deskripsi**: Membuat pengujian integrasi/unit test skenario keamanan untuk memverifikasi penegakan Row Level Security Supabase: user publik dapat membaca (SELECT), pemilik hanya dapat mengubah (UPDATE) dan menghapus (DELETE) kos miliknya sendiri, dan operasi ditolak (0 row updated / error) jika mencoba memodifikasi kos milik user lain.
- **File yang Disentuh**:
  - `test/security/rls_policies_test.dart`
  - `docs/TASKS.md` (pembaruan status akhir)
- **Perkiraan Baris Berubah**: ~120 baris
- **Cara Memverifikasi**:
  - Jalankan `flutter test test/security/rls_policies_test.dart`.
  - Jalankan `flutter test` untuk memastikan 100% test lulus.
  - Jalankan `flutter analyze` untuk memastikan kode bebas warning/lint.

---

## Matriks Pelacakan Status Task

| Task ID | Slice | Judul Task | Status | Commit Terkait |
| :--- | :--- | :--- | :--- | :--- |
| **T01** | Slice 1 | Konfigurasi Dependensi, Lingkungan, dan Tema | Selesai | feat(T01): inisialisasi dependensi, app config, dan app theme |
| **T02** | Slice 1 | Model Entitas Kos dan Serialisasi JSON | Selesai | feat(T02): implementasi model entitas kos dan serialisasi json |
| **T03** | Slice 1 | Abstraksi Repository dan Klien Supabase | Selesai | feat(T03): implementasi kos repository dan klien supabase |
| **T04** | Slice 1 | Halaman About Pengembang (NIM & Nama) | Selesai | feat(T04): implementasi about screen pengembang |
| **T05** | Slice 1 | Kerangka Navigasi dan Pengujian Koneksi Awal | Selesai | feat(T05): kerangka navigasi utama dan koneksi database |
| **T06** | Slice 2 | Komponen UI Kartu Kos (KosCard) & Format Rupiah | Selesai | feat(T06): buat komponen ui kos card dan format rupiah |
| **T07** | Slice 2 | State Management Katalog Kos Publik (Load-All) | Selesai | feat(T07): state management kos list provider load all |
| **T08** | Slice 2 | Kolom Pencarian Teks Bebas (Nama, Area, Alamat) | Selesai | feat(T08): fitur pencarian teks bebas nama, area, alamat |
| **T09** | Slice 3 | Logika Penyaringan Filter pada State Provider | Selesai | feat(T09): implementasi FilterCriteria dan logika filter pada KosListProvider |
| **T10** | Slice 3 | Komponen UI Lembar Penyaringan (FilterModal) | Selesai | feat(T10): buat FilterModal dan tombol filter dengan badge pada KosListScreen |
| **T11** | Slice 3 | Layar Detail Kos (KosDetailScreen) & Kontak Copyable | Selesai | feat(T11): buat KosDetailScreen dan FacilityItemWidget dengan kontak selectable |
| **T12** | Slice 3 | Integrasi Navigasi Detail Kos dan Penanganan Kosong | Selesai | feat(T12): hubungkan navigasi KosCard ke KosDetailScreen dan penanganan empty filter |
| **T13** | Slice 4 | AuthRepository dan AuthProvider (Supabase Auth) | Selesai | feat(T13): implementasi auth repository dan auth provider supabase |
| **T14** | Slice 4 | Layar Autentikasi Pemilik (AuthScreen: Login & Register) | Selesai | feat(T14): buat layar auth screen login dan register |
| **T15** | Slice 4 | Provider Kos Milik Pemilik (OwnerKosProvider) | Selesai | feat(T15): implementasi owner kos provider untuk kos milik sendiri |
| **T16** | Slice 4 | Layar Kelola Kos Pemilik (OwnerKosListScreen) | Selesai | feat(T16): buat layar kelola kos pemilik owner kos list screen |
| **T17** | Slice 5 | Validator Input Form Properti Kos & Mutasi CRUD | Selesai | feat(T17): validator input form dan perluasan mutasi crud repository & provider |
| **T18** | Slice 5 | Formulir Tambah Kos (KosFormScreen - Create) | Selesai | feat(T18): formulir tambah kos KosFormScreen mode create beserta widget test |
| **T19** | Slice 5 | Formulir Ubah Kos (KosFormScreen - Edit) | Selesai | feat(T19): formulir ubah kos KosFormScreen mode edit dan integrasi FAB |
| **T20** | Slice 5 | Aksi Hapus Kos Permanen dengan Konfirmasi | Selesai | feat(T20): aksi hapus kos permanen dengan dialog konfirmasi pada OwnerKosListScreen |
| **T21** | Slice 5 | Pengujian Otomatis Kebijakan RLS Supabase | Selesai | test(T21): suite pengujian keamanan Row Level Security (RLS) dan isolasi kepemilikan |
