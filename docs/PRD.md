# Product Requirements Document (PRD) — KosFinder v1.0

## 1. Masalah dan Tujuan yang Bisa Diukur

### 1.1 Masalah
1. Informasi kos tersebar di berbagai media sosial dan grup chat tanpa format terstandar.
2. Pencari kos sulit membandingkan harga bulanan, tipe kos, dan fasilitas antar kos secara cepat.
3. Pemilik kos kesulitan memperbarui informasi ketersediaan kamar yang dinamis kepada calon penyewa.

### 1.2 Tujuan yang Bisa Diukur (Measurable Goals)
1. **Kecepatan Penemuan:** Pencari kos dapat menemukan kos sesuai kriteria (area, harga maksimal, fasilitas) dalam waktu < 60 detik sejak aplikasi dibuka.
2. **Efisiensi Pembaruan Kamar:** Pemilik kos dapat memperbarui status/jumlah ketersediaan kamar dalam waktu < 30 detik setelah login.
3. **Akurasi Status Penuh:** 100% kos dengan jumlah kamar `0` otomatis menampilkan status "Penuh" secara real-time/saat data dimuat.

---

## 2. Pengguna

1. **Pencari Kos:** Mahasiswa atau masyarakat umum yang mencari kos di sekitar kampus/area tertentu. Menggunakan aplikasi tanpa perlu mendaftar atau login (tamu/publik).
2. **Pemilik Kos:** Pemilik atau pengelola properti kos yang mempublikasikan dan mengelola unit kosnya. Wajib mendaftar dan login menggunakan akun email dan password.

---

## 3. Scope Versi 1

### 3.1 Fitur yang MASUK (In-Scope)
- **Akses Publik Pencari (Tanpa Login):**
  - Melihat daftar katalog kos dengan mekanisme *load-all* (memuat seluruh data sekaligus).
  - Pencarian kata kunci teks bebas (*case-insensitive*) pada nama kos, area, dan alamat.
  - Penyaringan (filter) berdasarkan batas harga maksimal (Rupiah/bulan), tipe kos (Putra, Putri, Campur), dan checklist 5 fasilitas tetap.
  - Melihat detail kos lengkap beserta status ketersediaan kamar dan nomor kontak pemilik (dalam bentuk teks polos).
- **Akun Pemilik (Supabase Auth):**
  - Registrasi dan login dengan Email & Password.
  - Logout akun.
- **Pengelolaan Kos oleh Pemilik (CRUD):**
  - Menambah data kos baru (relasi *one-to-many*, 1 pemilik bisa mengelola > 1 kos).
  - Mengubah data kos miliknya sendiri (harga, fasilitas, alamat, tipe, kontak, jumlah kamar).
  - Menghapus data kos miliknya sendiri secara permanen (*hard delete*).
- **Aturan Data & Validasi Input:**
  - Ketersediaan kamar berupa integer (`>= 0`). Jika `0`, otomatis berlabel status "Penuh".
  - Checklist 5 fasilitas tetap: WiFi, AC, Kamar Mandi Dalam, Kasur, Parkir Motor.
  - Harga bulanan berupa Rupiah bulat dengan rentang Rp100.000 s.d. Rp50.000.000.
  - Kontak pemilik berupa teks angka valid diawali `08` atau `+62` dengan panjang 10–15 digit.
  - Batas panjang teks input: nama kos maks 100 karakter, area dan alamat maks 200 karakter, deskripsi maks 500 karakter.
  - Tampilan visual murni menggunakan ikon dan placeholder bawaan aplikasi.

### 3.2 Fitur yang TIDAK MASUK (Out-of-Scope)
- Pembayaran *online* (payment gateway).
- Fitur *chat* dalam aplikasi.
- *Deep link* / integrasi klik langsung ke WhatsApp / panggilan telepon otomatis.
- Ulasan (*review*) dan penilaian (*rating*).
- Rekomendasi kos berbasis AI.
- Verifikasi identitas / KTP pemilik kos.
- Upload berkas foto kos maupun input tautan (URL) gambar eksternal.
- Peta interaktif / Google Maps.
- Status *draft* atau pengarsipan sementara (*soft delete*).
- Reset password / lupa password via email.
- Paginasi atau *infinite scroll* (ditunda setelah v1).

---

## 4. Non-Functional Requirements (NFR)

1. **Keamanan (Security):** Seluruh operasi modifikasi data (`INSERT`, `UPDATE`, `DELETE`) pada database Supabase dilindungi Row Level Security (RLS) berbasis `auth.uid() = owner_id`. *(Uji: Eksekusi API update data kos milik user A menggunakan token auth user B menghasilkan error 403 / 0 baris terpengaruh).*
2. **Keandalan (Reliability):** Saat koneksi internet terputus, aplikasi tidak mengalami *crash* dan menampilkan antarmuka *error state* dengan tombol *Retry*. *(Uji: Matikan koneksi internet saat fetch data; aplikasi menampilkan pesan ramah tanpa unhandled exception).*
3. **Kemudahan Pakai (Usability):** Nomor kontak pemilik di halaman detail dapat disalin langsung (*selectable text / copyable*). Formulir tambah/edit memvalidasi batas teks (nama 100, area/alamat 200, deskripsi 500 char), harga (Rp100.000–Rp50.000.000), dan format kontak (08/+62) secara visual sebelum submit. *(Uji: Submit form tidak valid menandai field terkait dengan pesan error merah).*
4. **Performa (Performance):** Katalog kos dengan mekanisme *load-all* dimuat pada layar Android dalam waktu < 2 detik pada koneksi internet minimal 4G/10 Mbps. *(Uji: Pengukuran cold-start fetch query di emulator/device Android).*
5. **Privasi (Privacy):** Database Supabase hanya mengekspos field publik kos. Data kredensial pemilik (hash password, token auth) tidak pernah terekspos ke publik/tamu. *(Uji: Request query anonim ke Supabase tidak dapat membaca tabel `auth.users`).*

---

## 5. User Stories

- **US01:** Sebagai **Pencari Kos**, saya ingin **melihat seluruh katalog kos (load-all) dan detail informasinya**, agar **saya dapat mengetahui ketersediaan kamar, harga, dan kontak pemilik tanpa harus login**.
- **US02:** Sebagai **Pencari Kos**, saya ingin **mencari kos berdasarkan teks nama, area, atau alamat**, agar **saya cepat menemukan kos di lokasi yang saya tuju**.
- **US03:** Sebagai **Pencari Kos**, saya ingin **menyaring kos berdasarkan harga maksimal, tipe kos, dan 5 checklist fasilitas**, agar **hasil pencarian sesuai dengan anggaran dan preferensi saya**.
- **US04:** Sebagai **Pemilik Kos**, saya ingin **mendaftar dan masuk akun dengan email dan password**, agar **saya dapat mengakses fitur pengelolaan kos milik saya**.
- **US05:** Sebagai **Pemilik Kos**, saya ingin **menambahkan data kos baru dengan batasan input yang jelas**, agar **properti kos saya terdaftar secara valid dan dapat ditemukan oleh pencari kos**.
- **US06:** Sebagai **Pemilik Kos**, saya ingin **memperbarui informasi dan jumlah kamar kos milik saya**, agar **informasi yang tampil di aplikasi selalu akurat**.
- **US07:** Sebagai **Pemilik Kos**, saya ingin **menghapus kos milik saya secara permanen**, agar **properti yang sudah tidak disewakan tidak lagi muncul di publik**.

---

## 6. Acceptance Criteria

### US01: Melihat Daftar & Detail Kos
- **US01-AC1 (Data Normal - Load-all):**
  - **Given** aplikasi KosFinder dibuka oleh pengguna (tanpa login).
  - **When** halaman utama selesai memuat data dari Supabase.
  - **Then** seluruh daftar kartu kos langsung tampil (load-all) dengan nama, area, tipe, harga bulanan, dan status ketersediaan (label "Penuh" jika kamar = 0).
- **US01-AC2 (Detail Kos & Nomor Kontak):**
  - **Given** daftar kartu kos ditampilkan.
  - **When** pencari menekan salah satu kartu kos.
  - **Then** halaman detail menampilkan seluruh deskripsi, daftar 5 fasilitas dengan status aktif/tidak, serta nomor kontak pemilik dalam bentuk teks biasa.
- **US01-AC3 (Koneksi Gagal):**
  - **Given** perangkat tidak memiliki koneksi internet.
  - **When** pencari membuka aplikasi atau me-refresh daftar kos.
  - **Then** aplikasi menampilkan pesan "Gagal memuat data. Periksa koneksi internet Anda" dan tombol "Coba Lagi" tanpa mengalami *crash*.
- **US01-AC4 (Data Kosong):**
  - **Given** belum ada kos yang terdaftar di database.
  - **When** pencari membuka halaman utama.
  - **Then** aplikasi menampilkan teks/ilustrasi kosong: "Belum ada kos yang terdaftar".

### US02: Pencarian Berdasarkan Area / Kata Kunci
- **US02-AC1 (Pencarian Ditemukan - Case-Insensitive):**
  - **Given** terdapat kos dengan area "Pogung" dan "Gejayan".
  - **When** pencari mengetik "pogung" di kolom pencarian.
  - **Then** daftar yang muncul hanya kos yang mengandung kata "pogung" pada nama, area, atau alamat tanpa membedakan huruf besar/kecil.
- **US02-AC2 (Pencarian Data Kosong / Tidak Ditemukan):**
  - **Given** pencari berada di halaman utama.
  - **When** pencari mengetik kata kunci yang tidak ada kecocokannya (misal: "xyz123").
  - **Then** aplikasi menampilkan pesan "Tidak ada kos yang cocok dengan pencarian Anda" dan tidak memunculkan kartu kos apapun.

### US03: Penyaringan (Filter) Harga, Tipe, dan Fasilitas
- **US03-AC1 (Kombinasi Filter):**
  - **Given** pencari membuka lembar filter dan memilih tipe "Putri", harga maksimal Rp1.500.000, serta mencentang "WiFi" dan "AC".
  - **When** tombol "Terapkan Filter" ditekan.
  - **Then** daftar kos hanya menampilkan kos putri dengan harga <= Rp1.500.000 yang memiliki fasilitas WiFi DAN AC sekaligus.
- **US03-AC2 (Filter Menghasilkan Data Kosong):**
  - **Given** tidak ada kos yang memenuhi kombinasi kriteria filter yang dipilih.
  - **When** filter diterapkan.
  - **Then** aplikasi menampilkan status kosong "Tidak ada kos yang sesuai filter" disertai tombol untuk mereset filter.

### US04: Autentikasi Pemilik Kos
- **US04-AC1 (Registrasi & Login Berhasil):**
  - **Given** pemilik berada di form login/register.
  - **When** memasukkan email valid dan password minimal 6 karakter lalu menekan tombol masuk/daftar.
  - **Then** sesi autentikasi Supabase terbentuk dan pengguna diarahkan ke menu kelola kos.
- **US04-AC2 (Koneksi Gagal saat Login):**
  - **Given** koneksi internet bermasalah saat berada di layar login.
  - **When** pengguna menekan tombol login.
  - **Then** proses submit berhenti dan muncul notifikasi kesalahan jaringan ("Koneksi gagal. Silakan coba lagi").

### US05: Tambah Kos Baru
- **US05-AC1 (Validasi Input Gagal / Di Luar Batas):**
  - **Given** pemilik berada di formulir tambah kos.
  - **When** pemilik mengosongkan nama, atau mengisi nama > 100 char, area/alamat > 200 char, deskripsi > 500 char, harga < 100.000 atau > 50.000.000, atau kontak tidak berformat 08/+62 (10-15 digit).
  - **Then** form menandai field yang tidak valid dengan pesan error spesifik dan membatalkan penyimpanan data.
- **US05-AC2 (Berhasil Tambah Kos):**
  - **Given** formulir diisi lengkap dan sesuai seluruh aturan validasi.
  - **When** tombol simpan ditekan dalam kondisi online.
  - **Then** data tersimpan di Supabase dengan `owner_id` pemilik, dan kos baru langsung tampil di daftar kos milik saya.

### US06: Ubah Data Kos Milik Sendiri
- **US06-AC1 (Perubahan Ketersediaan Kamar Menjadi 0):**
  - **Given** pemilik membuka form edit kos miliknya yang sebelumnya memiliki 2 kamar.
  - **When** pemilik mengubah jumlah kamar menjadi 0 dan menekan simpan.
  - **Then** data tersimpan dan kos tersebut otomatis berstatus "Penuh" di katalog publik.
- **US06-AC2 (Upaya Mengubah Kos Milik Orang Lain):**
  - **Given** pengguna terautentikasi sebagai Pemilik A.
  - **When** Pemilik A mencoba mengeksekusi perintah update data kos milik Pemilik B (melalui manipulasi request).
  - **Then** Supabase RLS menolak transaksi (0 baris diperbarui / error unauthorized) dan data kos Pemilik B tetap utuh tidak berubah.
- **US06-AC3 (Koneksi Gagal saat Simpan Perubahan):**
  - **Given** koneksi internet terputus saat berada di form edit kos.
  - **When** pemilik menekan simpan perubahan.
  - **Then** form tidak keluar dan menampilkan peringatan "Gagal memperbarui data karena masalah jaringan".

### US07: Hapus Kos Milik Sendiri
- **US07-AC1 (Hapus Permanen Berhasil):**
  - **Given** pemilik membuka daftar kos miliknya sendiri dan memilih opsi hapus pada kos A.
  - **When** pemilik menyetujui dialog konfirmasi penghapusan permanen.
  - **Then** data kos A dihapus dari database Supabase (*hard delete*) dan hilang dari katalog publik seketika.
- **US07-AC2 (Upaya Menghapus Kos Milik Orang Lain):**
  - **Given** pengguna terautentikasi sebagai Pemilik A.
  - **When** terjadi pengiriman perintah delete terhadap ID kos milik Pemilik B.
  - **Then** Supabase RLS menolak perintah tersebut dan data kos Pemilik B tidak terhapus.
