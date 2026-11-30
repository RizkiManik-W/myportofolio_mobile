# Portfolio Mobile Project

[![myportofolio_mobile CI](https://github.com/RizkiManik-W/myportofolio_mobile/actions/workflows/main.yaml/badge.svg?branch=main)](https://github.com/RizkiManik-W/myportofolio_mobile/actions/workflows/main.yaml)

Nama : PUTU RIZKI MANIK WIDIADNYANA

NPM : 2506621900

Kelas : B

## About
Proyek ini adalah versi mobile dari website portofolio pribadi saya ([myportofolio](https://github.com/RizkiManik-W/myportofolio)) yang dibuat dengan Flutter. Proyek ini saya buat untuk belajar pengembangan aplikasi mobile multiplatform, dan sekarang sudah terhubung dengan backend Django portofolio saya melalui REST API (Project dan Experience).

## Tech Stack
- Dart
- Flutter (Material 3)
- material_ui (Material widgets, pengganti import `package:flutter/material.dart`)
- http (REST request ke API Django)
- provider (`MultiProvider` untuk `ApiClient` dan `AuthState`)
- json_serializable + build_runner (model JSON, file `*.g.dart` hasil generate)
- flutter_test + `MockClient` (widget test dan unit test)
- flutter_lints (static analysis)
- GitHub Actions + very_good_workflows (CI dan APK release)

Backend: [myportofolio](https://github.com/RizkiManik-W/myportofolio) (Django + Django REST Framework).

## Local Setup

### 1. Install Flutter SDK
Ikuti panduan resmi di https://docs.flutter.dev/get-started/install, lalu cek instalasi:
```bash
flutter doctor
```

### 2. Clone the repository
```bash
git clone https://github.com/RizkiManik-W/myportofolio_mobile.git
cd myportofolio_mobile
```

### 3. Install dependencies dan generate kode JSON
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```
`build_runner` membuat file `*.g.dart` untuk model di `lib/models/`. File ini tidak di-commit (lihat `.gitignore`), jadi jalankan perintah ini setiap selesai clone dan setiap kali model diubah.

### 4. Jalankan backend Django
Aplikasi membaca dan menyimpan data melalui API dari [myportofolio](https://github.com/RizkiManik-W/myportofolio). Di repository tersebut:
```bash
python -m venv env
env\Scripts\activate          # Windows (macOS/Linux: source env/bin/activate)
pip install -r requirements.txt
python manage.py migrate
python manage.py createsuperuser   # hanya superuser yang bisa menambah atau menghapus data
python manage.py runserver
```
Endpoint yang digunakan aplikasi:

| Method | Endpoint | Auth |
|---|---|---|
| `GET` | `/api/v1/projects/`, `/api/v1/experiences/` | publik |
| `POST` | `/api/v1/projects/`, `/api/v1/experiences/` | `Authorization: Token <key>` (superuser) |
| `DELETE` | `/api/v1/experiences/<id>/` | `Authorization: Token <key>` (superuser) |
| `POST` | `/api/v1/auth/token/` | username + password, mengembalikan token |
| `POST` | `/api/v1/auth/logout/` | `Authorization: Token <key>`, menghapus token |

### 5. Jalankan aplikasi
Alamat server diambil dari `API_BASE_URL` (lihat `lib/config.dart`):
```bash
# Chrome, terhubung ke Django di komputer ini
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000

# Emulator Android: default http://10.0.2.2:8000 sudah mengarah ke komputer ini
flutter run
```

Untuk melihat device yang tersedia (Chrome, emulator Android, dll.):
```bash
flutter devices
```

Saat aplikasi berjalan, tekan `r` untuk hot reload, `R` untuk hot restart, dan `q` untuk keluar.

### 6. Cek kualitas kode dan jalankan test
Pengecekan ini sama dengan yang dijalankan oleh CI:
```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test --coverage
```

## Project Structure
```bash
myportofolio_mobile/
├── pubspec.yaml
├── analysis_options.yaml
├── lib/
│   ├── main.dart                # MyApp: MultiProvider (ApiClient, AuthState) + MaterialApp
│   ├── config.dart              # API_BASE_URL (--dart-define)
│   ├── models/
│   │   ├── project.dart         # Project (@JsonSerializable)
│   │   └── experience.dart      # Experience (@JsonSerializable)
│   ├── services/
│   │   ├── api_client.dart      # ApiClient + ApiException (GET/POST/DELETE, token)
│   │   └── auth_state.dart      # AuthState (ChangeNotifier, token disimpan di memori)
│   ├── screens/
│   │   ├── menu.dart            # halaman utama (MyHomePage, InfoCard)
│   │   ├── login_screen.dart    # login dengan username/password Django
│   │   ├── project_list_screen.dart / project_detail_screen.dart
│   │   ├── project_form.dart    # form tambah proyek (POST)
│   │   ├── experience_list_screen.dart   # daftar pengalaman + tombol "+"
│   │   ├── experience_detail_screen.dart # semua field + hapus
│   │   └── experience_form.dart # form tambah pengalaman (POST)
│   ├── utils/
│   │   └── format.dart          # format tanggal
│   └── widgets/
│       ├── auth_guard.dart      # ensureLoggedIn(context)
│       ├── left_drawer.dart     # menu drawer (LeftDrawer)
│       └── project_card.dart    # tombol menu (ItemHomepage, ItemCard)
├── test/                        # unit test + widget test (fake server MockClient)
├── .github/workflows/main.yaml  # CI: pengecekan + APK release
├── tool/
│   └── halo_burhan.dart # contoh program Dart dari tutorial
├── docs/                # screenshot
├── android/ ios/ web/ windows/ linux/ macos/
└── README.md
```

## Tutorial 08
Di tutorial ini, saya melakukan setup Flutter SDK, membuat proyek `myportofolio_mobile`, memisahkan halaman utama ke `menu.dart`, mengubah `MyHomePage` menjadi `StatelessWidget`, dan membuat widget `InfoCard` dan `ItemCard` dengan SnackBar untuk setiap tombol.

Screenshot:
- [Tampilan ponsel](docs/tutorial08-mobile.png)
- [Tampilan desktop](docs/tutorial08-desktop.png)

## Tutorial 09
Di tutorial ini, saya menambahkan navigasi, layout, dan form ke aplikasi:
- Mengganti import `package:flutter/material.dart` dengan package `material_ui`.
- Membuat `LeftDrawer` dengan header dan dua menu: **Home** dan **Add Project**. Keduanya memakai `Navigator.pushReplacement` agar halaman tidak menumpuk di stack.
- Membuat `ProjectFormPage` (`StatefulWidget`) dengan `Form` dan `GlobalKey<FormState>`. Field-nya: Nama Proyek, Deskripsi, Kategori (dropdown), Teknologi, dan Tautan. Setiap field memiliki validator (tidak boleh kosong, deskripsi minimal 10 karakter, tautan harus URL valid).
- Tombol **Save** memvalidasi form, lalu menampilkan `AlertDialog` berisi data yang diinput. Menekan **OK** menutup dialog dan me-reset form.
- Tombol **Tambah Proyek** di halaman utama membuka form dengan `Navigator.push`, sehingga halaman utama tetap ada di bawahnya dan bisa kembali dengan tombol/gesture back.
- Refactor struktur file: halaman ke `lib/screens/`, widget reusable ke `lib/widgets/`.
- Menambahkan widget tests untuk drawer, navigasi, validasi form, dan dialog.

## Tutorial 10
Di tutorial ini, aplikasi saya hubungkan ke backend Django ([myportofolio](https://github.com/RizkiManik-W/myportofolio)):
- **Django:** menambahkan `TokenAuthentication`, endpoint login (`/api/v1/auth/token/`) dan logout (`/api/v1/auth/logout/`), serta `django-cors-headers` agar Flutter Web bisa mengakses API.
- **Model & API:** model `Project` dengan `json_serializable`, dan `ApiClient` (package `http`) untuk mengambil, menambah proyek, login, dan logout.
- **State:** `ApiClient` dan `AuthState` dibagikan ke seluruh aplikasi dengan `MultiProvider`. Token hanya disimpan di memori.
- **Halaman:** daftar proyek dari Django (**Lihat Proyek**), detail proyek, dan halaman login.
- **Proteksi:** **Tambah Proyek** wajib login dulu (`ensureLoggedIn`), lalu form mengirim `POST` dengan header `Authorization: Token ...`. Drawer menampilkan Login/Logout sesuai status login.
- **CI/CD:** GitHub Actions (`.github/workflows/main.yaml`) menjalankan format, analyze, dan test, lalu membuat APK release (`app-release-apk`).

Cara menjalankan dengan Django lokal:
```bash
dart run build_runner build --delete-conflicting-outputs
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```
Untuk emulator Android cukup `flutter run` (default `http://10.0.2.2:8000`).

## Notes
This is a learning project, so feel free to explore, modify, and improve it, hehe~.

## AI Disclosure
Saya menggunakan Claude Code (Anthropic) di VS Code untuk memahami instruksi tugas, membandingkannya dengan kode proyek, dan mengerjakan implementasi secara bertahap (step by step). Saya meninjau setiap perubahan dan melakukan commit sendiri.

Saya melakukan prompt pada claude untuk membuatkan step by step guide lengkap dengan penjelasan detil mengenai step yang dilakukan.

### Tugas 8
- **Tools:** Claude Code (Anthropic) di VS Code.
- **Strategi prompt:** Saya memberikan brief mengenai tugas dan meminta step by step untuk menyelesaikannya dan meminta penjelasan mengenai apa yang dilakukan di setiap step, sehingga saya paham jelas apa yang terjadi.
- **Parts yang dibantu AI :**
  - memilih **Experience** section dengan cara membaca `Experience` model di Django backend saya, lalu mencocokkan form fields (title, description, category, thumbnail, start date, end date) dan validasinya.
  - Membuat test `experience_form_test.dart`.
  - Drafting reflection yang nanti akan saya tulis sendiri.
- **Limitasi AI:** AI tidak dapat menjalankan appnya jadi saya harus mengekceknya sendiri melalui chrome.

### Tugas 9
- **Tools:** Claude Code (Anthropic) di VS Code.
- **Strategi prompt:** Saya memberikan brief mengenai tugas dan meminta step by step untuk menyelesaikannya dan meminta penjelasan mengenai apa yang dilakukan di setiap step, sehingga saya paham jelas apa yang terjadi.
- **Parts yang dibantu AI:**
  - Menemukan bahwa backend Django saya belum punya Experience API, lalu menambahkan `ExperienceSerializer`, endpoint `experiences/`, dan test-nya.
  - Menemukan bahwa `started_at` memakai `auto_now_add=True` (tanggal mulai dari app akan diabaikan), lalu menggantinya dengan `default=timezone.now`.
  - Model `Experience`, method baru di `ApiClient`, list/detail screen, refactor form Tugas 8 agar mengirim `POST` ke Django, dan tombol hapus.
  - Membuat unit test dan widget test (dengan fake server `MockClient`) serta draft jawaban reflection yang kemudian saya tulis ulang sendiri.
- **Limitasi AI:**
  - AI tidak dapat menjalankan app di Chrome atau emulator, jadi pengecekan end-to-end (login, simpan, hapus, dan test 401 dengan menghapus token di Django Admin) harus saya lakukan sendiri.
  - Dropdown kategori awalnya akan mengirim label `Part-Time`, padahal Django hanya menerima `part-time`; ini diperbaiki dengan map value/label.
  - Test menemukan bug pada kode AI sendiri: tombol Save tetap disabled di belakang dialog sukses. Selain itu ditemukan response DRF di-decode sebagai Latin-1 (tanpa charset), yang bisa merusak karakter seperti `é`.
  - Laptop saya tidak punya Android SDK, jadi APK release hanya di-build dan diverifikasi oleh CI.

## Progress Tugas

### Tugas 7
Identitas pada info card, mengganti color di ItemHomepage, button tambahan untuk skills, grid yang beradaptasi pada lebar screen dan tes.

### Tugas 8
- Membuat **Tambah Pengalaman** form (`ExperienceFormPage`) di `lib/screens/experience_form.dart`, yang berbasis django `Experience` model: Judul (title), Deskripsi (description), Kategori (category dropdown), Thumbnail (optional), Tanggal Mulai (start date), and Tanggal Selesai (optional end date), dengan tanggal dipilih melalui `showDatePicker()`.
- Validation: field yang diminta tidak boleh kosng atau hanya space, tittle paling panjang 255 karakter, deskripsi minimal 10 karakter, thumbnail harus `http`/`https` URL, dan end date tidak boleh sebelum start date.
- **Simpan** button menunjukkan summary dari input di sebuah `AlertDialog`; **OK** button menutup dialgod dan mereset form.
- menambahkan **Tambah Pengalaman** card (`Navigator.push`)di homepage dan sebuah **Add Experience** option (`Navigator.pushReplacement`) di drawer. Grid menunjukkan 2 columns di handphone dan semua cards di satu row di screen yang lebar.
- menambahkan 10 widget test (27 tests dan lulus), dan `flutter analyze` mereport tidak ad isu.

### Tugas 9
Section yang diintegrasikan dengan Django: **Experience** (selain Project dari Tutorial 10).
- **Django** ([myportofolio](https://github.com/RizkiManik-W/myportofolio)): `GET/POST /api/v1/experiences/` dan `GET/PUT/PATCH/DELETE /api/v1/experiences/<id>/`. Membaca data bersifat publik; menulis data membutuhkan token (atau session) milik owner. Ditambah 11 test Django baru.
- **Model:** `Experience` dengan `@JsonSerializable(fieldRename: FieldRename.snake)`, `@JsonKey(includeToJson: false)` pada `id` dan `star_count`, serta nilai default untuk field opsional `category` dan `thumbnail`. `ended_at = null` berarti experience masih berlangsung.
- **ApiClient:** `getExperiences()` (publik), `createExperience()` dan `deleteExperience()` (dengan `Authorization: Token <key>`). Response non-2xx melempar `ApiException`.
- **List screen** (card **Lihat Pengalaman** dan **View Experiences** di drawer): `FutureBuilder` dengan `Future` yang dibuat di `initState()`, `RefreshIndicator`, serta state loading, error (dengan tombol **Retry**), dan empty.
- **Detail screen:** menampilkan semua field. Jika sudah login, tombol hapus (dengan konfirmasi) mengirim `DELETE` lalu kembali ke list yang sudah di-refresh.
- **Form:** form dari Tugas 8 sekarang membutuhkan login (`ensureLoggedIn`) untuk dibuka dan di-submit, lalu mengirim `POST` dengan token dari `AuthState`. Status 401 akan logout dan meminta login ulang; error lain ditampilkan lewat SnackBar (400 menampilkan pesan dari Django). Setelah menyimpan, **Lihat Daftar** kembali ke list yang di-reload sehingga entri baru langsung muncul.
- **CI:** badge CI di bagian atas README ini; workflow membuat artifact `app-release-apk`.
- 111 test Flutter lulus, dan `dart format` serta `flutter analyze` tidak menemukan isu.

## Assignment Reflection

### Tugas 7

1. widget tree merupakan hirarki widgets yang mendeskripsikan Flutter UI. Setiap widget merupakah sebuah node, dan kebanyakan widgets meliputi satu child atau beberpa children. Di ap ini tree dimulai dari `MyApp` → `MaterialApp` → `MyHomePage` → `Scaffold`, lalu branch menjadi 'AppBar' dan body (`SafeArea` → `SingleChildScrollView` → `Column` → a `Row` of `InfoCard`s and a `GridView` of `ItemCard`s). Parent Child relationship bekerja dalam dua arah: parent melakukan pass constraint ke bawah (contohnya, `Expanded` mmeberi tahu `InfoCard` seberapa besar dirinya, dan `ConstrainedBox` mlimit page menjadi 960px), setiap child memilih size didalam constraint tersebut dan melakuka report  ke atas, lalu parent meletakannya. Parent juga melakukan pass **data** kebawah melalui constructor paramaters, seperti `InfoCard(title: 'NPM', content: npm)` dan `ItemCard(item)`. Ketika widget melaukan rebuilds, hanya subtreenya yang di rebuilt. 

2. Widget yang digunakan dalam proyek ini:
   - `MaterialApp`: root dari aplikasi; menyediakan tema Material, navigasi, dan judul aplikasi.
   - `MyApp` / `MyHomePage` (custom `StatelessWidget`): bootstrap aplikasi dan halaman utama.
   - `Scaffold`: layout dasar halaman dengan slot untuk app bar dan body, serta tempat munculnya SnackBar.
   - `AppBar`: bar di bagian atas yang menampilkan judul "MyPortfolio".
   - `SafeArea`: menjaga konten agar tidak tertutup notch dan system bar.
   - `SingleChildScrollView`: membuat halaman dapat di-scroll pada layar pendek sehingga tidak terjadi overflow.
   - `Center`: memposisikan konten di tengah secara horizontal pada layar lebar.
   - `ConstrainedBox`: membatasi lebar konten maksimal 960 px pada desktop.
   - `Column`: menyusun info card, teks sambutan, dan grid secara vertikal.
   - `Row`: menempatkan tiga `InfoCard` secara berdampingan.
   - `Expanded`: memberikan lebar yang sama untuk setiap `InfoCard` di dalam row.
   - `InfoCard` (custom): menampilkan satu informasi profil (NPM, Name, Class).
   - `Card`: permukaan Material dengan elevasi di dalam `InfoCard`.
   - `Padding`: memberikan jarak di sekitar konten.
   - `Text`: menampilkan teks (judul, label, dan pesan sambutan).
   - `SizedBox`: memberikan jarak vertikal yang tetap antar widget.
   - `LayoutBuilder`: membaca lebar yang tersedia sehingga grid dapat menampilkan 2 kolom di ponsel dan 4 kolom di layar yang lebih lebar.
   - `GridView.count`: menyusun tombol-tombol aksi dalam bentuk grid.
   - `ItemCard` (custom): satu tombol aksi berwarna yang dibuat dari model `ItemHomepage` (nama, ikon, warna).
   - `Material`: memberikan warna latar (`item.color`) dan sudut membulat pada setiap `ItemCard`.
   - `InkWell`: membuat kartu dapat ditekan dan menampilkan efek ripple.
   - `Icon`: menampilkan ikon dari setiap aksi.
   - `ScaffoldMessenger` dan `SnackBar`: menampilkan pesan "Kamu telah menekan tombol [nama]!" di bagian bawah layar.

3. `MaterialApp` melakukan set up pada app yang diperlukan oleh Material app: seperti tema, navigasi page, home page, dan `ScaffoldMessenger` yang digunakan oleh SnackBars. Ini digunakan sebagai root widget karena widgets yang berada dibawahnya akan melihat ke attaus melalui `BuildContext` (seperti `Theme.of(context)`); tanpa ini `Scaffold`, `AppBar`, dab `SnackBar` tidak akan memiliki theme atau navigator untuk digunakan.

4. `StatelessWidget` tidak memiliki state, ia hanya menampilkan data yang diterima, jadi hanya melakukan rebuild hanya ketika parent melakukan pass input baru. `StatefulWidget` menyimpan `State` object dan dapat memanggil `setState()` untuk redraw ketika data diubah. Saya disin menggunakan `StatelessWidget` untuk `MyHomePage`, `InfoCard`, dan `ItemCard` karena mereka hanya mendisplay fixed data, `StatefulWidget` dibutuhkan untuk forms, toggles, counters  atau list loaded dari Django API.

5. `BuildContext` merupakan sebuah widget location di dalam widget tree, di pass ke semua setiap `build` method. Ini memungkinkan widget untuk mencari ancestor dari node dan service yang diberikan. Di app ini, `Theme.of(context)` mendapatkan theme oclor untuk `AppBar`, dan `ScaffoldMessenger.of(context)` menampilkan SnackBar ketika `ItemCard` di tap.

6. **Hot reload** (`r`) memasukkan perubahan code ke app yang sedang berjalan dan melakukan rebuild UI tanpa menghilangkan state, sehingga perubahan visual langsung terlihat hampir seketika. **Hot restart** (`R`) juga memuat code baru tetapi me-reset semua state dan menjalankan app kembali dari `main()`. Hot restart diperlukan ketika perubahan mempengaruhi code yang hanya dijalankan sekali, seperti `main()`, `initState()`, atau variabel global/static, atau ketika mengubah widget dari stateless menjadi stateful. Full restart (stop lalu run ulang) diperlukan untuk perubahan di luar code Dart, seperti menambah package di `pubspec.yaml`, native code Android/iOS, atau assets.

### Tugas 8

1. `Navigato.push()` menambahkan page baru diatas stack, jadi page sebelumnya tetap berada dibawah dan use dapat kembali kesana dengan menggunakan back button. `Navigator.pushReplacement()` mereplace top page dengan yang baru, yang membuat old page di remove that tidak dapat kembali kesana. `Navigator.pop()` meremove top page dan mereturn page dibawahnya. **Tambah Pengalaman** car menggunakan `Navigator.push()`, jadi hompage tetpa berada di bawah form that user dapat kembali kesana dengan back button. **Home** option di drawer menggunakan `Navigator.pushReplacement()` to `MyHomePage`: form page diganti dengan new home page, jadi stack tidak terus berkembang setiap kali user berpindah dengan drawer. 

2. `Scaffold` memberikan stiap page frame yang sama: sebuah `appBar` slot di atas, sebuah `drawer` di samping, dan `body` untuk content. `AppBar` menunjukkan page tittle bersamma menu button yang membukan drawer, dan `Drawer` (`LeftDrawer`) merupakan satu widget yang digunakan pada homepage, the project forn, dan experience form, jadi navigation menu selalu sama. Contoh untuk theme color: the `AppBar` pada `MyHomePage`, `ProjectFormPage`, dan `ExperienceFormPage` semua menggunakan `Theme.of(context).colorScheme.primary` (indigo, dari `seedColorr` di `main.dart`). JIka theme color dirubah di satu tempat, semua juda akan terubah.

3. Form di susun sebagai single `column` dengan field yang mengisi width (`CrossAxisAlignment.stretch`), karena top-to-bottom order yang paling mudah untuk disi di phonescreen. `SizedBox` digunakan untuk spacing antara fields (16 px) dan sebelum button (24 px), jadi labels, error messages, dan input tidak saling bertumpuk. `padding` menambahkan space di screen edges, dan `ConstrainedBox` melimit form menjadi 600 px wide yang membuatnya tetap readable di desktop/chrome.  `SingleChildScrollView` membuat semuanya bisa discroll, jadi ketika sccreen pendek atau keyboard muncul, setiap field dan **Simpan** button tetap reachable tanpa overflowing. `SafeArea` memastikan konten tidak tertutup oleh notch atau system bars.

4. `GlobalKey<FormState>` merupakan kunci yang menghubungkan `Form` widget dengan statenya, jadi **Simpan** button dapat memanggil `_formKey.currentState!.validate()`. `validate()` menjalankan `validator` untuk setiap field, sebuah validator mereturn error message ketika input tidak valid, atau `null` ketika ia valid. `validate()` mereturn `true` hanya ketika setiap field valid, dan ketika itu summary dialog ditunjukkan. Contoh dari value yang di tolak: thumbnail `ftp://gambar`, Field menggunakan `TextInputType.url`, tetapi URL keyboard hanya menambahkan keys seperti  `/` and `.com`, user masih dapat mengetik atau paste text apapun, termasuk space atau sceheme selain `http`/`https`. Begitu juga, judul yang hanya berisi spasi tetap bisa diketik dengan keyboard biasa. Jadi input type dan keyboard hanya membantu user saat mengetik, sedangkan `validator` yang benar-benar memastikan input sesuai dengan aturan model.

### Assignment 9

1. `Map<String, dynamic>` mentah didalam widget tidak memiliki check: untuk setiap key, sebuah string bisa saya misspelled, setiap value dapat memiliki type yang salah, dan tidak ada yang memberi tahu widget mana yang di ecpect django. Dengan `@JsonSerializable`, `Experience` class adalah tempat yang mendeskripsikan APInya, dan `build_runner` mengenerate `fromJson`/`toJson` dari sana, jadi compiler mengecek tipe  (seperti `startedAt` merupakan `DateTime`, bukan string) dan setiap screen menggunakan konversi yang sama. `fieldRename: FieldRename.snake` merubah Dart camelcase menjadi Django snake_case secara otomatism dan `@JsonKey(includeToJson: false)` di `id` dan `star_count` menjaga agar nilai-nilai yang hanya ditetapkan oleh server tidak disertakan dalam isi permintaan (request body). Bug yang di cegah pada Experience section: jika saya menulis key secara manual dengan `startedAt` daripada `started_at`, DRF akan mengabaikan unknown key dan meyimpan nilai default (hari in) sebagai start dat. Request akan tetap mereturn 2-1, jadi tidak ada yang terlihat rusak, tapi untuk setiap experience akan memiliki start date ang salah. Generated code akan selalu menggunakan `started_at`, jadi ini tidak mungkin terjadi. (Model juka menyimpan `category` sebagai sebuah nilai django, seperti `part-time`, yang terpisah dari label `Part-Time` yang ditampilkan pada menu pilihan—sesuai dengan format yang diterima oleh atribut `choices` di Django.)

2. `build()` berjalan berkali kali (setelah `setState()`, ketika keyboard dibuka, atau ketika provider yang dipantau seperti `AuthState` berubah). Ketika `Future` dibuat disana, setiap rebuild akan mengirim `GET` request baru dan `FutureBuilder` akan lompat kembali ke loading spinner.  `initState()` berjalan hanya sekali, sehingga request hanya dikirmikan sekali dan hanya diulang ketika dibutuhkan (pull-to-refresh, **Retry**, atau setelah saving). `ApiClient` melempar `ApiException` alih-alih mereturn `null` karean `null` menyembunyikan alasan request gagal: aplikasi harus menangani kode status yang berbeda dengan cara yang berbeda pula—seperti kode 401 (mengharuskan pengguna untuk keluar dan masuk kembali), 403 (menandakan pengguna bukan pemilik sumber daya), atau 400 (menandakan data tidak valid). Sebuah exception meynimpan status code, tidak dapat diabaikan secara tidak sengaja, dan langsung menuju ke `snapshot.hasError` atau form `on ApiException catch` block.

3. `SessionAuthentication` dibuat untuk browsers: django menyimpan session di server dan browser mengirim `sessionid` cookie secara otomatis, sehingga writes juga memerlukan CSRF token. `TokenAuthentication` menggunakan sebuah key yang client tambahkan, `Authorization: Token <key>`. Flutter app bukan sebuah browser (`http` package tidak meyimpan cookies, dan mengambil CSRF token cukup sulit), jadi token lebih sederhana: token disimpan di `AuthState`, tidak memerlukan CSRF, dan dihapus (revoke) ketika logout. `SessionAuthentication` tetap diaktifkan karena website Django saya, Django Admin, dan browsable API dari DRF masih login menggunakan session cookie, sehingga API yang sama bisa melayani app dan browser sekaligus.

4. Job `build` menggunakan very_good_workflows: job ini meng-install Flutter dan packages, menjalankan `setup` saya (`build_runner`) untuk men-generate file `*.g.dart`, mengecek formatting dengan `dart format --set-exit-if-changed`, menjalankan `flutter analyze`, dan menjalankan semua test dalam urutan acak dengan coverage (tanpa menghitung `*.g.dart`). Job `build_apk` memiliki `needs: build`, jadi hanya berjalan jika semua pengecekan tersebut lulus. Setelah itu job ini menjalankan `flutter build apk --release` dan meng-upload hasilnya sebagai artifact `app-release-apk`. File `*.g.dart` dimasukkan ke `.gitignore` karena file tersebut di-generate dari model, bukan source code asli. Jika di-commit, file tersebut bisa menjadi kode yang basi (stale) dan membuat diff yang berantakan, dan CI tidak membutuhkannya di git karena step `setup` men-generate ulang file tersebut sebelum analyze, test, dan build.

