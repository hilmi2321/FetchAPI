# FetchAPI

FetchAPI adalah aplikasi iOS berbasis SwiftUI untuk menjelajahi film dan serial TV. Aplikasi mengambil daftar dan informasi judul dari The Movie Database (TMDB), lalu menampilkan poster, tahun rilis, rating, dan sinopsis.

## Fitur

- Menjelajahi daftar film dan serial TV.
- Mencari judul berdasarkan teks.
- Memfilter berdasarkan tahun rilis atau rating minimal 7.
- Memuat halaman film berikutnya melalui tombol **Load more movies**.
- Membuka halaman detail dengan poster, tahun, rating, dan sinopsis.
- Menambahkan atau menghapus film dan serial TV dari Favorites.
- Membuka detail judul dari daftar Favorites.
- Menyimpan pilihan Favorites secara lokal menggunakan `UserDefaults`.

## Teknologi

- Swift
- SwiftUI
- URLSession untuk permintaan API
- TMDB API untuk data film dan TV
- `UserDefaults` untuk menyimpan Favorites di perangkat

## Struktur proyek

```text
FetchAPI/
├── Models/       Model dan respons API untuk Movie dan TV
├── ViewModel/    Pengambilan data dan penyimpanan Favorites
└── Views/        Daftar Movie/TV, detail, dan Favorites
```

Titik masuk aplikasi ada di `FetchAPI/FetchAPIApp.swift`; navigasi tab utama berada di `FetchAPI/ContentView.swift`.

## Menjalankan aplikasi

1. Buka `FetchAPI.xcodeproj` di Xcode.
2. Pilih scheme **FetchAPI** dan simulator iPhone.
3. Tekan **Run**.

Aplikasi memerlukan koneksi internet untuk mengambil data dan poster dari TMDB.

### Konfigurasi TMDB API key

Key dibaca dari `TMDB_API_KEY` di `FetchAPI/Config/Secrets.xcconfig`. File ini diabaikan oleh Git. Saat menyiapkan checkout baru, salin `FetchAPI/Config/Secrets.example.xcconfig` menjadi `FetchAPI/Config/Secrets.xcconfig`, lalu isi key TMDB milikmu.

Key yang dimasukkan ke aplikasi iOS tetap dapat diekstrak dari app bundle. Untuk distribusi publik, gunakan backend perantara agar key tidak dikirim ke aplikasi klien.

## Screenshot

Screenshot berikut diambil dari tampilan aplikasi pada iPhone 16 Pro Simulator.

### Daftar film

![Halaman daftar film](docs/screenshots/movie-list.png)

### Daftar TV

![Halaman daftar TV](docs/screenshots/tv-list.png)

### Favorites

![Halaman Favorites](docs/screenshots/favorites.png)

### Detail film

![Halaman detail film](docs/screenshots/movie-detail.png)

### Detail TV

![Halaman detail TV](docs/screenshots/tv-detail.png)
