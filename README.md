# ![Library Icon](https://img.icons8.com/cotton/32/000000/library.png) Library Management System

![DEMO](images/DEMO.gif)

## 👥 Tim Pengembang

| No | Nama | NIM |
|----|------|-----|
| 1 | Galang Ramadani | 19241159 |
| 2 | Muhammad Dzaky Khairy | 19241015 |
| 3 | Nabila Stevani | 19240583 |
| 4 | Naufal Zidan | 19241017 |
| 5 | Rafa Mahesa | 19240338 |
| 6 | Zhafran | 19241288 |

## 📖 Pengenalan

Selamat datang di **Library Management System** — aplikasi pengelolaan perpustakaan modern yang dibangun dengan Flutter! ✨

Bosan dengan sistem perpustakaan yang ribet dan kuno? Aplikasi ini hadir untuk mengubah cara Anda mengelola buku dan anggota perpustakaan menjadi jauh lebih mudah, cepat, dan menyenangkan. Dilengkapi dengan fitur komentar, rating, hingga chatbot pintar yang siap membantu kapan saja, aplikasi ini dirancang agar pengalaman mengelola perpustakaan terasa modern dan intuitif.

Dibangun di atas **Flutter**, toolkit UI open-source besutan Google, aplikasi ini dapat berjalan mulus di Android, iOS, Linux, macOS, Windows, hingga web — semuanya dari satu basis kode yang sama. 🚀

### ✨ Fitur Unggulan

- 📚 **Manajemen Buku**: Tambah, ubah, dan hapus data buku dengan cepat dan mudah.
- 👥 **Manajemen Anggota**: Kelola data anggota perpustakaan — tambah, hapus, dan lihat detailnya kapan saja.
- 🤖 **Chatbot Cerdas**: Butuh bantuan? Tanyakan langsung ke chatbot kami yang ditenagai oleh Gemini API.
- ℹ️ **Halaman Tentang Kami**: Kenali lebih dekat perpustakaan dan aplikasi ini.

## 🗂️ Struktur Proyek

```bash
lib/
├── about_screen.dart                 # Layar Tentang Kami
├── admin_loans_screen.dart           # Layar manajemen peminjaman (admin)
├── api_service.dart                  # Service untuk komunikasi dengan API/backend
├── book_detail_screen.dart           # Layar detail buku
├── books_screen.dart                 # Layar daftar & manajemen buku
├── home_screen.dart                  # Layar utama (beranda)
├── login_screen.dart                 # Layar login pengguna
├── main.dart                         # Titik masuk utama aplikasi
├── member_book_detail_screen.dart    # Layar detail buku dari sisi anggota
├── member_dashboard_screen.dart      # Layar dashboard khusus anggota
├── member_detail_screen.dart         # Layar detail anggota (sisi admin)
├── member_login_screen.dart          # Layar login khusus anggota
├── member_profile_screen.dart        # Layar profil anggota
├── member_register_screen.dart       # Layar registrasi anggota baru
├── members_screen.dart               # Layar daftar & manajemen anggota
```

### 📄 Penjelasan File

- **main.dart**: Titik masuk utama aplikasi, mengatur `MaterialApp` beserta `Scaffold` utama lengkap dengan `Drawer` untuk navigasi.
- **api_service.dart**: Menangani seluruh komunikasi antara aplikasi dan API/backend, seperti pengambilan dan pengiriman data buku serta anggota.
- **login_screen.dart**: Layar login untuk admin/pustakawan sebelum mengakses fitur pengelolaan perpustakaan.
- **home_screen.dart**: Menyajikan layar beranda dengan tampilan menyambut, memakai gradasi warna dan kartu-kartu fitur yang menarik.
- **books_screen.dart**: Mengatur tampilan daftar buku, serta memungkinkan penambahan, penghapusan, dan pelihatan detail buku.
- **book_detail_screen.dart**: Menampilkan informasi lengkap sebuah buku, lengkap dengan komentar dan rating dari pengguna.
- **admin_loans_screen.dart**: Mengelola data peminjaman buku dari sisi admin, termasuk memantau status pinjaman anggota.
- **members_screen.dart**: Mengatur tampilan daftar anggota, serta memungkinkan penambahan, penghapusan, dan pelihatan detail anggota.
- **member_detail_screen.dart**: Menampilkan informasi lengkap seorang anggota (dilihat dari sisi admin), termasuk foto dan deskripsi.
- **member_login_screen.dart**: Layar login khusus untuk anggota perpustakaan.
- **member_register_screen.dart**: Layar pendaftaran akun baru bagi calon anggota perpustakaan.
- **member_dashboard_screen.dart**: Dashboard utama yang dilihat anggota setelah berhasil login, menampilkan ringkasan aktivitas mereka.
- **member_profile_screen.dart**: Menampilkan dan mengelola data profil pribadi anggota.
- **member_book_detail_screen.dart**: Menampilkan detail buku dari sudut pandang anggota, lengkap dengan opsi peminjaman.
- **about_screen.dart**: Menyediakan informasi seputar aplikasi dan perpustakaan.

> ⚠️ **Catatan**: Berdasarkan struktur folder `lib/` terbaru, fitur **Chatbot** (`chatbot_screen.dart`) belum terlihat dalam daftar file saat ini. Jika fitur ini masih digunakan di aplikasi, silakan tambahkan kembali file terkait; jika sudah tidak digunakan, bagian fitur Chatbot pada README ini bisa disesuaikan atau dihapus.

## 📸 Tangkapan Layar

### Layar Utama
<img src="images/drawer.png" width="200" alt="Home Screen"/>
<img src="images/home.png" width="200" alt="Home Screen"/>
<img src="images/home2.png" width="200" alt="Drawe Screen"/>

### Manajemen Buku
<img src="images/book.png" width="200"/>
<img src="images/bookDetails.png" width="200"/>
<img src="images/addBook.png" width="200"/>

### Manajemen Anggota
<img src="images/membres.png" width="200"/>
<img src="images/detailsM.png" width="200"/>
<img src="images/searchMember.png" width="200"/>

### Chatbot
<img src="images/chatbot.png" width="200"/>

### Tentang Kami
<img src="images/about.png" width="200"/>

## 📝 Catatan

> Proyek Flutter ini dibuat oleh **EL MOUADDIBE Zaid** untuk Ujian Mobile di ENSET Mohammadia | 28/05/2024
