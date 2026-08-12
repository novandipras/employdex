# EmployDex

EmployDex adalah aplikasi Flutter untuk menampilkan direktori karyawan dari DummyJSON. Aplikasi ini memakai arsitektur feature-based dengan pemisahan `data`, `domain`, dan `presentation`, serta menggunakan BLoC untuk mengelola state UI.

## Fitur Utama

- Daftar karyawan dari endpoint `GET /users`.
- Detail karyawan dari endpoint `GET /users/{id}`.
- Pencarian karyawan dengan debounce RxDart 400 ms.
- Infinite scroll dengan throttle dan droppable request.
- Pagination berhenti otomatis saat seluruh data sudah dimuat.
- Favorit karyawan tersimpan menggunakan `SharedPreferences`.
- Dark mode dan light mode dari tombol matahari/bulan di AppBar daftar karyawan.
- Setting theme tersimpan menggunakan `SharedPreferences`.
- Pull-to-refresh pada halaman daftar dan detail.
- Skeleton loading untuk daftar, pagination, dan detail.
- Error state untuk koneksi terputus, data kosong, dan error server.
- Tombol retry pada error state awal.
- Tombol retry pada snackbar saat error terjadi tetapi data lama masih tampil.
- Routing terpusat menggunakan `AppRouter.generateRoute`.
- `EmployeesPage` menjadi initial route aplikasi.

## Teknologi

- Flutter
- Dart
- `flutter_bloc` untuk state management
- `dio` untuk HTTP client
- `get_it` untuk dependency injection
- `shared_preferences` untuk penyimpanan favorit dan theme
- `rxdart` untuk debounce/throttle stream event
- `skeletonizer` untuk loading placeholder
- `flutter_lints` untuk linting

## Struktur Proyek

```text
lib/
├── main.dart
├── core/
│   ├── app/                    # Root widget aplikasi
│   ├── bloc/                   # BaseBloc dan state umum
│   ├── di/                     # Dependency injection GetIt
│   ├── errors/                 # Exception aplikasi
│   ├── navigation/             # AppRouter.generateRoute
│   └── theme/                  # ThemeController dan ThemeControllerScope
└── features/
    └── employee/
        ├── data/               # Model dan repository implementation
        ├── domain/             # Entity dan repository contract
        └── presentation/       # BLoC, pages, dan widgets
```

## Alur Aplikasi

`main.dart` hanya melakukan bootstrap:

```dart
await configureDependencies();
runApp(const EmployDexApp());
```

`EmployDexApp` berada di `lib/core/app/employ_dex_app.dart`. Widget ini bertanggung jawab untuk:

- membuat `ThemeController`;
- membaca theme awal dari `SharedPreferences`;
- membungkus app dengan `ThemeControllerScope`;
- memasang `MaterialApp`;
- memakai `EmployeesPage.routeName` sebagai `initialRoute`;
- memakai `AppRouter.generateRoute` untuk navigasi.

## Routing

Routing dikelola di `lib/core/navigation/app_router.dart`.

Route yang tersedia:

- `/` menuju `EmployeesPage`
- `/employee-detail` menuju `EmployeeDetailPage`

Route daftar karyawan juga membuat `EmployeeBloc` dan langsung memanggil:

```dart
EmployeesRequested()
```

Jadi halaman awal langsung memuat data karyawan.

## State Management

State dasar dikelola oleh `BaseBloc` melalui enum `BlocStatus`.

State yang digunakan:

- `initial`
- `loading`
- `loadingMore`
- `loaded`
- `empty`
- `failure`
- `noInternet`
- `updated`

`EmployeeBloc` mengelola:

- load halaman pertama;
- search;
- pagination;
- favorite toggle;
- refresh favorite setelah kembali dari detail.

`EmployeeDetailBloc` mengelola:

- load detail karyawan;
- status favorite pada detail;
- favorite toggle pada detail.

## Pagination

Pagination memakai flag:

```dart
hasReachedMax
```

Flag ini aktif jika:

- jumlah data yang sudah dimuat sudah mencapai `total`; atau
- API mengembalikan list kosong saat request halaman berikutnya.

Jika `hasReachedMax` sudah `true`, event `MoreEmployeesRequested` tidak akan memanggil API lagi.

## Error Dan Retry

Jika halaman pertama gagal dimuat:

- list menampilkan error state dengan tombol `Coba lagi`;
- detail menampilkan error state dengan tombol `Coba lagi`.

Jika error terjadi saat data lama masih tampil, misalnya pagination atau refresh detail gagal:

- data lama tetap ditampilkan;
- snackbar muncul dengan pesan error;
- snackbar memiliki tombol `Coba lagi` untuk retry request.

Network error memakai state `noInternet`, sedangkan error server memakai state `failure`.

## Dark Mode Dan Light Mode

Tombol theme berada di AppBar halaman daftar karyawan.

- Ikon matahari tampil saat aplikasi sedang light mode.
- Ikon bulan tampil saat aplikasi sedang dark mode.
- Saat tombol ditekan, `ThemeController.toggleTheme()` mengubah `ThemeMode`.
- Nilai theme disimpan ke `SharedPreferences` dengan key:

```text
is_dark_mode
```

Saat aplikasi dibuka lagi, `ThemeController` membaca key tersebut untuk menentukan theme awal.

## Favorit

Favorite ID disimpan di `SharedPreferences` dengan repository `EmployeeRepositoryImpl`.

Favorite dapat diubah dari:

- card karyawan di halaman daftar;
- AppBar halaman detail.

Saat kembali dari halaman detail ke halaman daftar, list menjalankan `EmployeeFavoritesRefreshed` agar ikon favorite tetap sinkron.

## Menjalankan Aplikasi

Ambil dependency:

```sh
flutter pub get
```

Jalankan aplikasi:

```sh
flutter run
```

## Makefile

Project menyediakan target berikut:

```sh
make lint
make test
make coverage
```

Artinya:

- `make lint` menjalankan pengecekan class private dan `flutter analyze`.
- `make test` menjalankan semua test.
- `make coverage` menjalankan test dengan coverage.

## Test

Project memiliki unit test dan widget test.

Unit test mengecek logic tanpa UI besar, misalnya:

- `EmployeeBloc`
- `EmployeeDetailBloc`
- `EmployeeModel`
- `EmployeeRepositoryImpl`
- `ThemeController`

Widget test mengecek UI dan interaksi, misalnya:

- halaman daftar karyawan;
- halaman detail karyawan;
- routing;
- root app `EmployDexApp`;
- tombol theme matahari/bulan;
- retry button saat error.

Menjalankan semua test:

```sh
flutter test
```

Menjalankan unit test tertentu:

```sh
flutter test test/employee_bloc_test.dart
flutter test test/employee_detail_bloc_test.dart
flutter test test/employee_model_test.dart
flutter test test/employee_repository_impl_test.dart
flutter test test/theme_controller_test.dart
```

Menjalankan widget test tertentu:

```sh
flutter test test/employees_page_test.dart
flutter test test/employee_detail_page_test.dart
flutter test test/app_router_test.dart
flutter test test/employ_dex_app_test.dart
```

## Verifikasi

Sebelum submit perubahan, jalankan:

```sh
make lint
make test
```

Atau langsung:

```sh
flutter analyze
flutter test
```
