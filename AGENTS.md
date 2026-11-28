# Panduan & Aturan Kerja Agen AI (AGENTS.md)

Dokumen ini berisi pedoman, batasan, dan aturan operasional bagi agen AI yang bekerja pada proyek **KosFinder**. Semua agen AI wajib membaca, memahami, dan mematuhi aturan berikut sebelum melakukan perubahan kode atau dokumentasi.

---

## 1. Konteks Proyek & Dokumen Acuan

KosFinder adalah aplikasi pencarian dan penyewaan kos berbasis mobile. Setiap pengerjaan fitur, perbaikan bug, atau pembaruan kode harus selalu merujuk pada dokumentasi resmi proyek:
- **`docs/PRD.md`**: *Product Requirement Document* (cakupan fitur, persona pengguna, alur bisnis, spesifikasi fungsional).
- **`docs/ARCHITECTURE.md`**: Arsitektur sistem, struktur folder, pola *state management*, dan integrasi layanan.
- **`docs/TASKS.md`**: Daftar tugas (*backlog*), rincian pekerjaan, status pengerjaan, dan ID task.

---

## 2. Cara Kerja (Workflow & Rules of Engagement)

- **Satu Task per Permintaan**: Kerjakan hanya satu task dalam satu permintaan/instruksi. Jangan mencampur beberapa pekerjaan berbeda sekaligus.
- **Batasan Modifikasi File**: Jangan mengubah file di luar cakupan task yang sedang dikerjakan. Hindari modifikasi liar atau *side-effect refactoring*.
- **Rencanakan Terlebih Dahulu**: Untuk perubahan berskala besar atau perubahan struktural, ajukan rencana dan minta persetujuan terlebih dahulu sebelum mulai menulis kode.
- **Solusi Paling Sederhana**: Pilih selalu pendekatan yang paling sederhana, jelas, dan mudah dipelihara (*Keep It Simple*). Hindari *over-engineering*.
- **Konfirmasi Penambahan Dependensi**: Dilarang keras menambah package atau pustaka baru ke `pubspec.yaml` tanpa persetujuan eksplisit dari pemilik proyek.

---

## 3. Teknologi Utama

- **Framework**: Flutter
- **State Management**: Provider
- **Backend as a Service**: Supabase (Database, Auth, Storage)

---

## 4. Keamanan (Security)

- **Tanpa Kredensial Sensitif**: Tidak boleh menyimpan API key rahasia, kata sandi, token, atau informasi privat secara *hardcoded* di dalam kode sumber.
- **Larangan `service_role` Key**: `service_role` key **tidak pernah** boleh digunakan di dalam aplikasi klien. Gunakan hanya `anon` key dengan konfigurasi aman.
- **Row Level Security (RLS)**: Seluruh hak akses, otorisasi data, dan pembatasan akses data wajib ditegakkan langsung melalui kebijakan **Row Level Security (RLS)** di Supabase.

---

## 5. Standar Git & Commit

- **Satu Task, Satu Commit**: Setiap commit harus mewakili penyelesaian satu task spesifik.
- **Format Pesan Commit**: Pesan commit wajib secara eksplisit menyebutkan ID task terkait (sesuai daftar di `docs/TASKS.md`).
  - Contoh: `feat(TASK-01): implementasi halaman login` atau `fix(TASK-04): perbaiki overflow pada card listing kos`.

---

## 6. Definition of Done (DoD)

Sebuah task hanya dapat dinyatakan selesai jika:
1. **`flutter analyze` bersih**: Bebas dari pesan kesalahan (*error*) maupun peringatan (*warning/lint*).
2. **`flutter test` lulus**: Seluruh pengujian berjalan sukses tanpa ada yang gagal.
3. **Aplikasi berhasil dijalankan di device**: Terverifikasi dapat berjalan di emulator/simulator atau *device* fisik.
4. **Laporan Pengujian Lengkap**: Laporkan secara jujur dan transparan apa saja yang telah diuji serta **apa yang belum diuji** (misal: skenario khusus atau *edge cases*).

---

## 7. Informasi Pengembang (Halaman About)

Halaman **About** aplikasi wajib menampilkan identitas pemilik proyek sebagai berikut:
- **NIM**: `2415051090`
- **Nama**: `I Ketut Bagus Brihaspati`
