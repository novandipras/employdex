# EmployDex

Direktori karyawan Flutter yang mengambil data dari DummyJSON.

## Fitur

- Pencarian dengan debounce RxDart 400 ms.
- Infinite scroll dengan throttle dan droppable request.
- Favorit tersimpan menggunakan SharedPreferences.
- `BaseBloc` mengelola enum state, error, debounce, dan throttle untuk seluruh BLoC.
- Widget khusus untuk kondisi koneksi terputus, data kosong, dan error server.
- Halaman detail memanggil `GET /users/{id}` melalui `EmployeeDetailBloc`.
- Tombol favorit reusable tersedia pada list dan AppBar detail.
- Pull-to-refresh dengan always-scrollable tersedia pada list dan detail.
- AppBar reusable menjaga style daftar dan detail tetap konsisten.
- Dio sebagai HTTP client dan GetIt sebagai dependency injector.
- Log request, response, dan error Dio tampil di console pada mode debug.
- Shimmering skeleton card untuk loading daftar, pagination, dan detail.

## Struktur

```text
lib/
├── core/                       # Komponen bersama: DI, error, dan BaseBloc
└── features/
    └── employee/
        ├── data/               # Model dan implementasi repository
        ├── domain/             # Entity dan kontrak repository
        └── presentation/       # BLoC, halaman, dan widget
```

## Menjalankan

```sh
flutter pub get
flutter run
```

Verifikasi proyek:

```sh
make lint
make test
make coverage
```
