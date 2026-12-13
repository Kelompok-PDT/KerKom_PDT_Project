# KerKom_PDT_Project — Hello Monday

Storefront fashion **Hello Monday** untuk brand KerKom PDT. Satu aplikasi Flutter Web berisi
storefront dan admin, dengan REST API Express 5 + Prisma 7 di atas MariaDB dari XAMPP.

Panduan ini ditujukan untuk **Windows 10/11 yang masih kosong** — belum ada Flutter, Node.js,
Git, Chrome, maupun XAMPP. Ikuti berurutan dari atas.

> **Status proyek saat ini:** backend sudah berjalan (`GET /api/products`, seed 2 produk,
> gambar di `/uploads`). Aplikasi Flutter baru berupa _shell_: tema, router 4 halaman + 404,
> model, dan API client. Halaman landing/katalog/detail/admin masih placeholder, jadi
> "berhasil" di panduan ini berarti API mengembalikan data dan aplikasi terbuka serta
> navigasi antar-route berjalan — bukan toko yang sudah selesai.

---

## 0. Yang akan dijalankan

Dua proses berjalan bersamaan di dua jendela PowerShell:

| Proses               | Alamat                     | Perintah                           |
| :------------------- | :------------------------- | :--------------------------------- |
| Backend Express      | `http://localhost:3000`    | `npm run dev`                      |
| Frontend Flutter Web | dibuka Chrome oleh Flutter | `flutter run -d chrome`            |
| Database MariaDB     | `127.0.0.1:3306`           | Start MySQL di XAMPP Control Panel |

Saat development, Flutter memanggil API langsung ke `http://localhost:3000` tanpa flag
tambahan dan tanpa Caddy.

### Struktur folder

```
KerKom_PDT_Project/
  app/        # Flutter Web (Dart)
  backend/    # Express 5 + TypeScript + Prisma 7
  assets/     # foto produk sumber untuk seed
  doc/        # tutorial dan diagram
  README.md
```

---

## 1. Prasyarat dan versi

| Perangkat       | Versi yang dipakai      | Keterangan                                   |
| :-------------- | :---------------------- | :------------------------------------------- |
| Windows         | 10 atau 11 (64-bit)     | PowerShell dipakai untuk semua perintah      |
| Git for Windows | terbaru                 | Wajib untuk Flutter, bukan hanya untuk clone |
| Node.js         | LTS 24 atau lebih baru  | Proyek diuji di Node 24.3.0                  |
| npm             | ikut Node.js            | tidak perlu instal terpisah                  |
| XAMPP           | PHP 8.x, MariaDB 10.4.x | Jangan pakai Prisma 8 (butuh MariaDB 10.11+) |
| Flutter SDK     | stable, minimal 3.47.3  | Proyek diuji di Flutter 3.47.3 / Dart 3.13.3 |
| Google Chrome   | terbaru                 | Target `flutter run -d chrome`               |

Catatan versi: `pubspec.yaml` meminta Dart `^3.13.3`, jadi Flutter stable terbaru aman.
Prisma dikunci di `7.10.1`; **jangan upgrade ke Prisma 8** selama database masih MariaDB
bawaan XAMPP.

---

## 2. Siapkan folder proyek

Letakkan proyek di path pendek tanpa spasi dan bukan folder OneDrive, misalnya
`C:\Projects\KerKom_PDT_Project`. Path berspasi biasanya tetap jalan, tetapi memperpanjang
risiko masalah build di Windows.

Jika punya akses Git:

```powershell
mkdir C:\Projects
cd C:\Projects
git clone <URL_REPO> KerKom_PDT_Project
cd KerKom_PDT_Project
```

Jika menerima folder ZIP: ekstrak ke `C:\Projects\KerKom_PDT_Project`, lalu buka PowerShell
di folder itu.

Semua perintah berikut diawali dari folder proyek kecuali disebutkan lain.

---

## 3. Install Git for Windows

1. Unduh dari <https://git-scm.com/download/win>, jalankan installer, klik **Next** sampai
   selesai (opsi default sudah benar).
2. Tutup PowerShell, buka lagi, lalu cek:

```powershell
git --version
```

Harus keluar versi, misalnya `git version 2.4x.x.windows.1`. Jika tidak, ulangi installer dan
pastikan opsi _Add Git to PATH_ tidak dimatikan.

---

## 4. Install Node.js

1. Unduh **LTS** Windows Installer (`.msi`) dari <https://nodejs.org/en/download>.
2. Jalankan installer, biarkan semua opsi default (centang _Add to PATH_).
3. Tutup dan buka lagi PowerShell, lalu cek:

```powershell
node -v
npm -v
```

Harus keluar nomor versi. Jika `npm` gagal dengan pesan
`npm.ps1 cannot be loaded because running scripts is disabled`, jalankan sekali:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

lalu buka PowerShell baru.

---

## 5. Install XAMPP dan siapkan database

### 5.1 Install

1. Unduh XAMPP for Windows dari <https://www.apachefriends.org/download.html>.
2. Install ke `C:\xampp` (default). Tidak perlu mengubah komponen apa pun.
3. Buka **XAMPP Control Panel**, klik **Start** pada baris **MySQL**.
   - Apache hanya perlu dinyalakan bila ingin membuka phpMyAdmin.
   - Jika muncul peringatan port 3306 dipakai, lihat bagian Troubleshooting.

### 5.2 Buat database

Database bernama `hello_monday_db`. Ada dua cara; pilih salah satu.

**Cara A — biarkan Prisma membuatnya (dipakai di panduan ini).**
Perintah `prisma migrate dev` di langkah 7 akan membuat database otomatis karena user
`root` punya hak penuh.

**Cara B — buat manual lewat phpMyAdmin.**
Start **Apache** dan **MySQL**, buka <http://localhost/phpmyadmin> → tab **Databases** →
nama `hello_monday_db`, collation `utf8mb4_unicode_ci` → **Create**.

### 5.3 Password root

XAMPP secara default memberi user `root` **tanpa password**. Jika Anda pernah mengubahnya, catat
password itu karena akan dipakai di `DATABASE_URL`.

---

## 6. Install Flutter dan Chrome

### 6.1 Chrome

Install Google Chrome dari <https://www.google.com/chrome/>. Flutter Web memakai Chrome untuk
menjalankan aplikasi.

### 6.2 Flutter SDK

1. Buka <https://docs.flutter.dev/get-started/install/windows/web>, unduh **Flutter SDK**
   versi **stable** (file `.zip`), bukan installer pihak ketiga.
2. Ekstrak ke `C:\dev\flutter` sehingga file `flutter.bat` berada di
   `C:\dev\flutter\bin\flutter.bat`.
   - Jangan ekstrak ke `C:\Program Files` (butuh hak admin dan path berspasi).
   - Jangan ekstrak ke folder OneDrive.
3. Tambahkan Flutter ke PATH:
   - Tekan **Win**, ketik `environment`, buka **Edit the system environment variables**.
   - **Environment Variables…** → pada **User variables** pilih **Path** → **Edit** → **New**
     → isi `C:\dev\flutter\bin` → **OK** semua.
4. Tutup semua PowerShell, buka baru, lalu:

```powershell
flutter --version
```

Run pertama mengunduh Dart SDK dan butuh beberapa menit. Jika muncul
`flutter is not recognized`, PATH belum terbaca — buka terminal baru.

5. Cek toolchain:

```powershell
flutter doctor
```

Yang penting untuk proyek ini:

- **Flutter** dan **Chrome**: harus terdeteksi.
- **Android toolchain**, **Visual Studio**, dan **Android Studio**: boleh `[X]`, tidak dipakai.
- Jika Chrome tidak terdeteksi, pastikan Chrome terpasang, lalu jalankan ulang.

6. Pastikan target web aktif:

```powershell
flutter config --enable-web
flutter devices
```

`flutter devices` harus menampilkan `Chrome (web)`.

---

## 7. Setup dan jalankan backend

Buka PowerShell, masuk ke folder backend:

```powershell
cd C:\Projects\KerKom_PDT_Project\backend
```

### 7.1 Buat file `.env`

File ini **tidak ikut repository** (di-gitignore), jadi harus dibuat manual. Isinya:

```
DATABASE_URL="mysql://root@127.0.0.1:3306/hello_monday_db"
PORT=3000
```

Membuatnya lewat PowerShell (paling aman, tidak berubah jadi `.env.txt`):

```powershell
@'
DATABASE_URL="mysql://root@127.0.0.1:3306/hello_monday_db"
PORT=3000
'@ | Set-Content -Encoding ascii .env
```

Jika root punya password, tulis `mysql://root:PASSWORD@127.0.0.1:3306/hello_monday_db`.
Karakter khusus seperti `@`, `:` atau `/` di password harus di-URL-encode
(misalnya `@` menjadi `%40`).

### 7.2 Install dependency

```powershell
npm install
```

Proses ini juga menjalankan `prisma generate` otomatis lewat `postinstall`. Folder client
hasil generate (`prisma/generated/`) memang tidak ikut Git; itulah sebabnya langkah ini wajib.
Jika muncul peringatan engine Prisma, biarkan saja selama tidak berakhir `npm error`.

### 7.3 Migrasi dan seed

Pastikan **MySQL XAMPP sudah Start**, lalu:

```powershell
npm run db:migrate
npx prisma db seed
```

Yang diharapkan:

- `db:migrate` membuat database `hello_monday_db`, menerapkan migrasi
  `20261201125659_init`, dan berakhir `Your database is now in sync with your schema`.
- `db:seed` menyalin 4 foto dari `..\assets\products\` ke `uploads\products\` dan menulis
  2 produk, lalu mencetak `seeded 2 products`.

Seed memakai _upsert_ berdasarkan `slug`, jadi aman dijalankan ulang.

### 7.4 Jalankan API

```powershell
npm run dev
```

Biarkan jendela ini terbuka. Log yang benar:

```
Server is running on http://localhost:3000
```

Jangan set `NODE_ENV=production` di mesin lokal: CORS dan penyajian `/uploads` hanya aktif
saat mode development.

---

## 8. Uji backend

Buka **PowerShell kedua** (jendela backend tetap berjalan).

```powershell
curl.exe -s http://localhost:3000/api/products
```

Harus `200` dan berisi array dua produk `wish-me-luck-tee` dan `i-aint-faking-tee`, dengan
`price` berupa integer `149000`, `sizes` array, dan `images` berupa path `/uploads/...`.

Cek route yang tidak ada:

```powershell
curl.exe -s -o NUL -w "%{http_code}`n" http://localhost:3000/api/nope
```

Harus `404` dengan body JSON `{"error":"not found"}`.

Cek gambar produk:

```powershell
curl.exe -I http://localhost:3000/uploads/products/wish-me-luck-tee-front.jpeg
```

Harus `HTTP/1.1 200 OK` dengan `Content-Type: image/jpeg`.

> `curl` di PowerShell adalah alias `Invoke-WebRequest`. Selalu tulis `curl.exe` agar
> perintah di panduan ini bekerja apa adanya.

---

## 9. Setup dan jalankan Flutter

Buka **PowerShell ketiga**, masuk ke folder app:

```powershell
cd C:\Projects\KerKom_PDT_Project\app
flutter pub get
flutter run -d chrome
```

- `flutter pub get` harus berakhir `Got dependencies!`.
- `flutter run -d chrome` membuka Chrome. Saat aplikasi termuat, alamat biasanya
  `http://localhost:<port>` dengan routing hash.

Tidak perlu `--dart-define`. Build debug otomatis memakai `http://localhost:3000`; build
release memakai origin yang sama dengan situs (untuk produksi di belakang Caddy).

### 9.1 Yang harus terlihat

| URL                          | Isi                                           |
| :--------------------------- | :-------------------------------------------- |
| `/#/`                        | teks `LANDING` dan tombol `KATALOG`           |
| `/#/katalog`                 | AppBar `KATALOG`                              |
| `/#/produk/wish-me-luck-tee` | teks `wish-me-luck-tee`                       |
| `/#/admin`                   | AppBar `ADMIN`                                |
| `/#/tidak-ada`               | `404`, path yang diminta, tombol `KE BERANDA` |

**Catatan routing:** Saat development pakai Caddy di port 8080, route di atas diakses melalui `http://localhost:8080`. Tanpa Caddy, Flutter harus menghubungkan langsung ke `http://localhost:3000` dan routing file/`index.html` harus dihandle oleh Express.

Klik `KATALOG` dari landing harus berpindah halaman tanpa reload penuh.

Catatan: halaman masih placeholder, jadi **belum ada request API dari UI**. Data produk
diverifikasi lewat `curl` di langkah 8. Refresh pada `/#/katalog` aman karena routing
memakai hash; `/katalog` tanpa `#` akan 404 di server statis — itu bukan bug.

Hentikan Flutter dengan `Ctrl+C` di terminalnya.

---

## 10. Menjalankan test

### 10.1 Frontend (dari folder `app`)

```powershell
flutter analyze
flutter test
flutter build web
```

Hasil yang diharapkan:

| Perintah            | Output                   |
| :------------------ | :----------------------- |
| `flutter analyze`   | `No issues found!`       |
| `flutter test`      | `+10: All tests passed!` |
| `flutter build web` | `✓ Built build/web`      |

`flutter test` mencakup 6 test shell (tema, spasi, font, base URL), 1 test router, dan 3 test
model/repository. Build web pertama bisa 1–3 menit.

### 10.2 Backend (dari folder `backend`)

```powershell
npm run typecheck
```

Tidak ada output dan exit code 0 berarti TypeScript lolos. Backend belum punya test suite;
verifikasi perilakunya lewat `curl` di langkah 8.

### 10.3 Cek status migrasi (opsional)

```powershell
npx prisma migrate status
```

Harus berakhir `Database schema is up to date!`.

---

## 11. Checklist setup berhasil

- [ ] `git --version`, `node -v`, `npm -v`, dan `flutter --version` keluar nomor versi.
- [ ] `flutter doctor` mendeteksi Flutter dan Chrome.
- [ ] MySQL di XAMPP Control Panel berstatus **Running**.
- [ ] `npm install` selesai tanpa `npm error`.
- [ ] `npm run db:migrate` melaporkan schema in sync.
- [ ] `npx prisma db seed` mencetak `seeded 2 products`.
- [ ] `npm run dev` mencetak `Server is running on http://localhost:3000`.
- [ ] `curl.exe -s http://localhost:3000/api/products` mengembalikan 2 produk.
- [ ] `curl.exe -I .../uploads/products/wish-me-luck-tee-front.jpeg` mengembalikan `200`.
- [ ] `flutter analyze` bersih, `flutter test` 10 lulus, `flutter build web` sukses.
- [ ] `flutter run -d chrome` membuka aplikasi dan semua route di tabel 9.1 berfungsi.

---

## 12. Perintah harian (setelah setup selesai)

```powershell
# 1. XAMPP Control Panel -> Start MySQL

# 2. Terminal backend
cd C:\Projects\KerKom_PDT_Project\backend
npm run dev

# 3. Terminal Flutter
cd C:\Projects\KerKom_PDT_Project\app
flutter run -d chrome
```

Menghentikan: `Ctrl+C` di masing-masing terminal, lalu **Stop** MySQL di XAMPP.

---

## 13. Troubleshooting

| Gejala                                        | Penyebab                                   | Perbaikan                                                                                                                             |
| :-------------------------------------------- | :----------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------ |
| `flutter` / `dart` tidak dikenali             | PATH belum terbaca                         | Tutup semua PowerShell, buka baru; cek `C:\dev\flutter\bin` ada di Path user                                                          |
| `npm.ps1 cannot be loaded`                    | Execution policy PowerShell                | `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`, buka terminal baru                                                             |
| `P1001: Can't reach database server`          | MySQL belum Start atau port salah          | Start MySQL di XAMPP; cek `netstat -ano \| findstr :3306`                                                                             |
| `P1000: Authentication failed`                | Password root tidak cocok                  | Sesuaikan `DATABASE_URL` dengan password root XAMPP                                                                                   |
| `P1003: Database does not exist`              | `migrate dev` tidak bisa membuat DB        | Buat `hello_monday_db` manual di phpMyAdmin (langkah 5.2 cara B)                                                                      |
| `EADDRINUSE :3000`                            | Port API dipakai proses lain               | Tutup prosesnya, atau ubah `PORT` di `.env` **dan** jalankan Flutter dengan `--dart-define=API_BASE_URL=http://localhost:<port-baru>` |
| `EADDRINUSE :3306`                            | Ada MySQL lain (mis. MySQL Installer)      | Hentikan service itu (`services.msc` → MySQL80 → Stop) atau ubah port XAMPP dan `DATABASE_URL`                                        |
| `Cannot find module .../prisma/generated/...` | Client Prisma belum digenerate             | `npx prisma generate` di folder `backend`                                                                                             |
| `XMLHttpRequest error` di browser             | Backend mati, atau `NODE_ENV=production`   | Nyalakan `npm run dev`; hapus `NODE_ENV=production`                                                                                   |
| Gambar produk 404                             | Seed belum jalan / backend mati            | `npx prisma db seed`, cek `backend\uploads\products\` berisi 4 JPEG                                                                   |
| `prisma migrate dev` minta reset              | Database berisi data lama yang tidak cocok | Hanya untuk data dev: ketik `y`. Jangan lakukan di database berisi data penting                                                       |
| `version solving failed` saat `pub get`       | Flutter terlalu lama                       | Update Flutter stable, minimal 3.47.3                                                                                                 |
| Build web lambat / gagal aneh                 | Antivirus memindai build                   | Kecualikan `C:\dev\flutter`, folder proyek, dan `%LOCALAPPDATA%\Pub\Cache`                                                            |
| Chrome tidak terbuka                          | Chrome tidak terpasang / tidak terdeteksi  | Install Chrome, atau set `CHROME_EXECUTABLE` ke `chrome.exe`                                                                          |
| Refresh `/katalog` jadi 404                   | Routing memakai hash                       | Buka `/#/katalog`; path bersih baru berlaku setelah deploy Caddy                                                                      |

---

## 14. Batasan yang perlu diketahui

- **Bukan toko transaksional.** Tidak ada akun, cart, checkout, pembayaran, ongkir, atau stok.
  Pembelian diarahkan ke WhatsApp.
- Backend baru menyediakan `GET /api/products` (produk aktif). CRUD admin, upload gambar,
  Basic Auth, Caddy, dan cloudflared masih rencana.
- Halaman Flutter masih placeholder; UI katalog/detail/admin belum diimplementasikan.
- Prisma 7 tetap dipakai. Jangan naik ke Prisma 8 sebelum MariaDB dinaikkan ke 10.11+.
- `.env`, `node_modules`, `uploads/`, dan client Prisma hasil generate tidak masuk Git.
  Di mesin baru, semuanya dibuat ulang lewat langkah 7.
- Data seed adalah data contoh. Menghapus database lalu mengulang langkah 7 aman selama
  tidak ada data produksi di dalamnya.
