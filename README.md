# KerKom_PDT_Project — Panduan Instalasi & Setup Windows 11

Project ini adalah storefront fashion **Hello Monday** untuk brand KerKom PDT. Isinya:

- `app/` — aplikasi Flutter Web (storefront dan halaman admin).
- `backend/` — REST API Express 5 + TypeScript + Prisma 7.
- `assets/` — foto produk untuk data seed.
- Database MariaDB dari XAMPP.

Panduan ini khusus untuk **Windows 11 64-bit yang masih kosong** dan fokus pada instalasi serta
setup project sampai aplikasi berjalan di Chrome. Ikuti langkahnya berurutan dari atas. Semua
perintah ditulis untuk **PowerShell** dan dijalankan dari folder proyek kecuali disebutkan lain.

> **Catatan gambar:** Semua tangkapan layar ada di `doc/tutorial_setup_img/`. Versi di gambar
> (Git 2.44.0, Node.js 20.10.0, XAMPP 8.2.12) bisa berbeda dengan versi terbaru saat ini.
> Layar dan pilihan yang perlu diklik tetap sama. Untuk versi yang dipakai, lihat tabel di
> Bagian 1.

### Komponen yang akan berjalan setelah setup

| Komponen             | Alamat                     | Cara menjalankan                   |
| :------------------- | :------------------------- | :--------------------------------- |
| Database MariaDB     | `127.0.0.1:3306`           | **Start MySQL** di XAMPP Control Panel |
| Backend Express      | `http://localhost:3000`    | `npm run dev`                      |
| Frontend Flutter Web | dibuka oleh Flutter        | `flutter run -d chrome`            |

Saat development, Flutter otomatis memanggil API di `http://localhost:3000` tanpa flag tambahan.

---

## 1. Prasyarat dan versi

| Perangkat       | Versi yang dipakai                              | Kegunaan di proyek ini                     |
| :-------------- | :---------------------------------------------- | :----------------------------------------- |
| Windows         | 11 (64-bit)                                     | Sistem operasi tempat semua langkah dijalankan |
| Git for Windows | terbaru                                         | Clone repo dan syarat menjalankan Flutter  |
| Node.js         | LTS 24 atau lebih baru (disarankan 26 LTS; diuji 24.3.0) | Menjalankan backend Express      |
| npm             | ikut Node.js                                    | Memasang dependency backend                |
| XAMPP           | PHP 8.x dan MariaDB 10.4.x                      | Database lokal `hello_monday_db`           |
| Google Chrome   | terbaru                                         | Menjalankan aplikasi Flutter Web           |
| Flutter SDK     | stable, minimal 3.47.3 (diuji 3.47.3 / Dart 3.13.3) | Menjalankan aplikasi Flutter Web       |

Catatan penting sebelum mulai:

- Simpan proyek di path pendek **tanpa spasi** dan **bukan folder OneDrive**, misalnya
  `C:\Projects\KerKom_PDT_Project`.
- Simpan Flutter SDK di `C:\dev\flutter` (juga tanpa spasi).
- Installer butuh izin Administrator. Jika muncul dialog **User Account Control (UAC)**,
  klik **Yes**.
- Setelah selesai memasang sebuah tool, **tutup semua jendela PowerShell lalu buka PowerShell
  baru** supaya perubahan PATH terbaca.
- `app/pubspec.yaml` meminta Dart `^3.13.3`, jadi Flutter stable terbaru aman.
- Prisma dikunci di `7.10.1`. **Jangan upgrade ke Prisma 8** selama database masih MariaDB
  bawaan XAMPP.

---

## 2. Ambil URL repository dari GitHub

Langkah ini untuk mencatat alamat repository yang akan di-clone di Bagian 4.

1. Buka <https://github.com/Kelompok-PDT/KerKom_PDT_Project> di browser.
2. Klik tombol hijau **Code**.
3. Pastikan tab **HTTPS** yang terpilih.
4. Salin URL yang tampil:
   `https://github.com/Kelompok-PDT/KerKom_PDT_Project.git`

![Tombol Code di halaman repository GitHub](doc/tutorial_setup_img/01-github-tombol-code.png)

*Gambar 2.1 — Tombol **Code** di halaman repository.*

![Dropdown clone berisi URL HTTPS](doc/tutorial_setup_img/02-github-clone-url-https.png)

*Gambar 2.2 — Tab **HTTPS** berisi URL clone lengkap. Gunakan tombol salin di kanan kotak URL.*

URL ini dibutuhkan di Bagian 4. Jika memilih **Download ZIP** dari menu yang sama, ekstrak ZIP
ke `C:\Projects\KerKom_PDT_Project`. Git tetap wajib dipasang karena Flutter membutuhkannya.

---

## 3. Install Git for Windows

Git dipakai untuk mengambil kode proyek dan wajib terpasang sebelum Flutter dijalankan.

### 3.1 Unduh installer

1. Buka <https://git-scm.com/download/win>.
2. Klik tautan **Click here to download** untuk versi **64-bit Git for Windows Setup**.
3. Jalankan file `.exe` yang sudah terunduh. Jika muncul dialog izin, klik **Yes**.

![Halaman download Git for Windows](doc/tutorial_setup_img/03-git-halaman-download.png)

*Gambar 3.1 — Halaman download Git; tautan merah menunjuk installer 64-bit.*

### 3.2 Lisensi

Hanya informasi lisensi GNU General Public License. Klik **Next**.

![License Information Git](doc/tutorial_setup_img/04-git-license-gnu.png)

*Gambar 3.2 — Layar License Information.*

### 3.3 Lokasi, komponen, dan Start Menu

1. **Select Destination Location** — biarkan `C:\Program Files\Git`, klik **Next**.
2. **Select Components** — biarkan pilihan default (biarkan _Add a Git Bash Profile to Windows
   Terminal_ tidak dicentang bila tidak diperlukan), klik **Next**.
3. **Select Start Menu Folder** — biarkan `Git`, klik **Next**.

![Lokasi instalasi Git](doc/tutorial_setup_img/05-git-lokasi-install.png)

*Gambar 3.3 — Lokasi instalasi default `C:\Program Files\Git`.*

![Pilih komponen Git](doc/tutorial_setup_img/06-git-pilih-komponen.png)

*Gambar 3.4 — Komponen tambahan Git; pilihan default sudah benar.*

![Folder Start Menu Git](doc/tutorial_setup_img/07-git-start-menu-folder.png)

*Gambar 3.5 — Nama shortcut di Start Menu.*

### 3.4 Editor default dan nama branch awal

1. **Choosing the default editor used by Git** — biarkan **Use Vim** atau pilih editor lain
   yang sudah terpasang (misalnya VS Code). Pilihan ini tidak memengaruhi proyek, klik **Next**.
2. **Adjusting the name of the initial branch** — biarkan **Let Git decide** atau pilih
   **Override** dengan nama `main`. Pilihan ini hanya berlaku untuk `git init` baru dan tidak
   mengubah repository yang di-clone, klik **Next**.

![Pilih editor default Git](doc/tutorial_setup_img/08-git-pilih-editor.png)

*Gambar 3.6 — Editor default Git.*

![Nama branch awal Git](doc/tutorial_setup_img/09-git-nama-branch-awal.png)

*Gambar 3.7 — Nama branch awal untuk repository baru.*

### 3.5 PATH, SSH, dan HTTPS

1. **Adjusting your PATH environment** — pilih opsi kedua,
   **Git from the command line and also from 3rd-party software**. Ini yang membuat perintah
   `git` bisa dipakai di PowerShell. Jangan pilih opsi pertama.
2. **Choosing the SSH executable** — biarkan **Use bundled OpenSSH**, klik **Next**.
3. **Choosing HTTPS transport backend** — biarkan **Use the OpenSSL library**, klik **Next**.

![Pengaturan PATH Git](doc/tutorial_setup_img/10-git-pengaturan-path.png)

*Gambar 3.8 — Pilih opsi kedua agar `git` dikenali di PowerShell.*

![Pilihan SSH executable](doc/tutorial_setup_img/11-git-ssh-executable.png)

*Gambar 3.9 — SSH executable; cukup gunakan bawaan Git.*

![HTTPS transport backend](doc/tutorial_setup_img/12-git-https-transport.png)

*Gambar 3.10 — Library HTTPS; biarkan OpenSSL.*

### 3.6 Line ending, terminal, dan pull

1. **Configuring the line ending conversions** — biarkan opsi pertama,
   **Checkout Windows-style, commit Unix-style line endings**, klik **Next**.
2. **Configuring the terminal emulator** — biarkan **Use MinTTY**, klik **Next**.
3. **Choose the default behavior of `git pull`** — biarkan **Fast-forward or merge**,
   klik **Next**.

![Pengaturan line ending Git](doc/tutorial_setup_img/13-git-line-ending.png)

*Gambar 3.11 — Konversi line ending untuk Windows.*

![Terminal emulator Git Bash](doc/tutorial_setup_img/14-git-terminal-emulator.png)

*Gambar 3.12 — Terminal emulator; MinTTY adalah default.*

![Perilaku git pull](doc/tutorial_setup_img/15-git-pull-behavior.png)

*Gambar 3.13 — Perilaku `git pull` default.*

### 3.7 Credential helper, opsi tambahan, dan selesai

1. **Choose a credential helper** — biarkan **Git Credential Manager**, klik **Next**.
2. **Configuring extra options** — biarkan **Enable file system caching** tercentang dan
   **Enable symbolic links** kosong, klik **Next**.
3. **Configuring experimental options** — biarkan kedua pilihan kosong, klik **Install**.
4. Tunggu proses selesai, lalu klik **Finish**.

![Credential helper Git](doc/tutorial_setup_img/16-git-credential-helper.png)

*Gambar 3.14 — Credential helper untuk menyimpan login Git.*

![Opsi tambahan Git](doc/tutorial_setup_img/17-git-opsi-extra.png)

*Gambar 3.15 — Opsi tambahan; file system caching boleh tetap aktif.*

![Opsi experimental Git](doc/tutorial_setup_img/18-git-opsi-experimental.png)

*Gambar 3.16 — Opsi experimental tidak perlu diaktifkan; klik **Install**.*

![Instalasi Git selesai](doc/tutorial_setup_img/19-git-install-selesai.png)

*Gambar 3.17 — Wizard selesai; klik **Finish**.*

### 3.8 Verifikasi Git

Tutup semua PowerShell, buka PowerShell baru, lalu jalankan:

```powershell
git --version
```

Harus keluar versi, misalnya `git version 2.44.0.windows.1`. Jika muncul pesan `git is not
recognized`, ulangi installer dan pastikan opsi PATH di langkah 3.5 dipilih dengan benar, lalu
buka PowerShell baru lagi.

![Cek versi Git di PowerShell](doc/tutorial_setup_img/20-git-cek-versi-git.png)

*Gambar 3.18 — Hasil `git --version` yang benar.*

---

## 4. Clone repository ke folder proyek

Buka PowerShell baru, lalu jalankan perintah berikut satu per satu:

```powershell
mkdir C:\Projects -Force
cd C:\Projects
git clone https://github.com/Kelompok-PDT/KerKom_PDT_Project.git KerKom_PDT_Project
cd C:\Projects\KerKom_PDT_Project
dir
```

Yang diharapkan:

- Perintah `git clone` menampilkan progres unduhan dan berakhir tanpa error.
- `dir` menampilkan folder `app`, `assets`, `backend`, `doc`, dan file `README.md`.
- Jika muncul pesan folder sudah ada, pilih nama folder lain atau hapus folder lama yang masih
  kosong, lalu ulangi `git clone`.

**Alternatif memakai ZIP:** unduh ZIP dari tombol **Code → Download ZIP**, lalu ekstrak isinya
ke `C:\Projects\KerKom_PDT_Project`. Pastikan tidak ada folder bersarang ganda
(`C:\Projects\KerKom_PDT_Project\KerKom_PDT_Project`) — cek dengan `dir` bahwa `backend` langsung
berada di dalam folder proyek. Git tetap harus terpasang untuk langkah Flutter.

Mulai sekarang, semua perintah dijalankan dari `C:\Projects\KerKom_PDT_Project` (atau subfolder
yang disebutkan). Jika membuka jendela PowerShell baru, jangan lupa `cd` ke folder proyek lagi.

---

## 5. Install Node.js dan npm

Backend Express membutuhkan Node.js LTS. Paket **npm** sudah ikut terpasang dan tidak perlu
diinstal terpisah.

### 5.1 Unduh installer

1. Buka <https://nodejs.org/en/download>.
2. Pada kartu **LTS** (Recommended For Most Users), pilih **Windows Installer** (file `.msi`,
   64-bit).
3. Jalankan file `.msi` yang terunduh.

![Halaman download Node.js](doc/tutorial_setup_img/21-nodejs-halaman-download.png)

*Gambar 5.1 — Pilih Windows Installer pada kolom LTS. Gambar memakai Node 20.10.0; pilih versi
LTS terbaru (minimal Node 24).*

### 5.2 Wizard installer Node.js

1. **Welcome** — klik **Next**.
2. **End-User License Agreement** — centang **I accept the terms in the License Agreement**,
   klik **Next**.
3. **Destination Folder** — biarkan `C:\Program Files\nodejs\`, klik **Next**.
4. **Custom Setup** — biarkan semua fitur default aktif, terutama **Add to PATH**, klik **Next**.
5. **Tools for Native Modules** — biarkan kosong (tidak dicentang), klik **Next**.
6. **Ready to install** — klik **Install**.
7. Jika muncul **User Account Control**, klik **Yes**. Tunggu sampai proses selesai.
8. **Completed** — klik **Finish**.

![Welcome installer Node.js](doc/tutorial_setup_img/22-nodejs-installer-welcome.png)

*Gambar 5.2 — Layar Welcome Node.js Setup.*

![License Agreement Node.js](doc/tutorial_setup_img/23-nodejs-license-agreement.png)

*Gambar 5.3 — Centang persetujuan lisensi sebelum klik **Next**.*

![Lokasi instalasi Node.js](doc/tutorial_setup_img/24-nodejs-install-location.png)

*Gambar 5.4 — Lokasi default `C:\Program Files\nodejs\`.*

![Custom Setup Node.js](doc/tutorial_setup_img/25-nodejs-custom-setup.png)

*Gambar 5.5 — Custom Setup; pastikan **Add to PATH** tetap aktif.*

![Tools for Native Modules](doc/tutorial_setup_img/26-nodejs-native-modules.png)

*Gambar 5.6 — Tools for Native Modules; biarkan kosong lalu klik **Next**.*

![Ready to install Node.js](doc/tutorial_setup_img/27-nodejs-ready-to-install.png)

*Gambar 5.7 — Siap dipasang; klik **Install**.*

![Konfirmasi UAC Node.js](doc/tutorial_setup_img/28-nodejs-uac-yes.png)

*Gambar 5.8 — Klik **Yes** pada dialog User Account Control.*

![Instalasi Node.js selesai](doc/tutorial_setup_img/29-nodejs-install-selesai.png)

*Gambar 5.9 — Instalasi selesai; klik **Finish**.*

### 5.3 Verifikasi Node.js dan npm

Tutup semua PowerShell, buka PowerShell baru, lalu jalankan:

```powershell
node -v
npm -v
```

Keduanya harus keluar nomor versi, misalnya `v24.x.x` dan `11.x.x`.

![Cek versi Node.js dan npm](doc/tutorial_setup_img/30-nodejs-cek-versi-cmd.png)

*Gambar 5.10 — Contoh hasil `node -v` dan `npm -v`.*

### 5.4 Jika npm diblokir PowerShell

Jika `npm -v` gagal dengan pesan
`npm.ps1 cannot be loaded because running scripts is disabled on this system`, jalankan sekali:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

Jika muncul pertanyaan konfirmasi, ketik `Y` lalu Enter. Tutup PowerShell, buka lagi, lalu ulangi:

```powershell
npm -v
```

Perintah ini hanya mengubah kebijakan untuk user Anda sendiri dan cukup untuk menjalankan npm.

![Perintah Set-ExecutionPolicy](doc/tutorial_setup_img/31-nodejs-set-execution-policy-powershell.png)

*Gambar 5.11 — Perintah `Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned`;
jalankan di PowerShell Windows 11.*

---

## 6. Install XAMPP dan siapkan database

XAMPP menyediakan MariaDB yang dipakai backend lewat Prisma.

### 6.1 Unduh XAMPP

1. Buka <https://www.apachefriends.org/download.html>.
2. Pada bagian **XAMPP for Windows**, pilih versi PHP 8.x terbaru yang tersedia (64-bit), lalu
   klik **Download (64 bit)**.
3. Jalankan file `.exe` yang terunduh.

![Halaman download XAMPP](doc/tutorial_setup_img/32-xampp-halaman-download.png)

*Gambar 6.1 — Halaman download XAMPP. Gambar menandai versi 8.2.12; pilih versi PHP 8.x
terbaru yang tersedia.*

### 6.2 Jalankan installer XAMPP

1. Jika muncul dialog UAC, klik **Yes**.
2. **Select Components** — biarkan komponen default: **Apache**, **MySQL**, **PHP**, dan
   **phpMyAdmin**. Komponen lain seperti FileZilla, Mercury, Tomcat, dan Perl tidak dipakai
   proyek ini; biarkan atau hilangkan sesuai selera. Klik **Next**.
3. **Select installation folder** — biarkan `C:\xampp`, klik **Next**.
4. Klik **Next** sampai **Install**, tunggu proses selesai, lalu klik **Finish**.

![Pilih komponen XAMPP](doc/tutorial_setup_img/33-xampp-pilih-komponen.png)

*Gambar 6.2 — Select Components; Apache, MySQL, PHP, dan phpMyAdmin sudah tercentang.*

![Folder instalasi XAMPP](doc/tutorial_setup_img/34-xampp-folder-install.png)

*Gambar 6.3 — Folder instalasi default `C:\xampp`.*

### 6.3 Jalankan Apache dan MySQL

1. Buka **XAMPP Control Panel** dari Start Menu (atau jalankan `C:\xampp\xampp-control.exe`).
2. Pada baris **Apache**, klik **Start**. Pada baris **MySQL**, klik **Start**.
3. Tunggu sampai kolom **Service** keduanya berwarna hijau dengan status **Running**.

![XAMPP Control Panel](doc/tutorial_setup_img/35-xampp-control-panel.png)

*Gambar 6.4 — XAMPP Control Panel; Apache dan MySQL berstatus Running.*

![Apache dan MySQL berjalan](doc/tutorial_setup_img/36-xampp-apache-mysql-running.png)

*Gambar 6.5 — Status kedua module Running; MySQL memakai port 3306.*

Catatan:

- **MySQL wajib berjalan** untuk proyek ini (port `3306`).
- **Apache** (port `80`/`443`) hanya diperlukan untuk membuka halaman `http://localhost` dan
  phpMyAdmin. Boleh dimatikan jika tidak dipakai.
- Biarkan XAMPP Control Panel terbuka dan MySQL tetap **Running** selama setup dan saat backend
  dijalankan.

Verifikasi instalasi XAMPP:

1. Buka <http://localhost> di browser. Harus tampil halaman **Welcome to XAMPP**.
2. Buka <http://localhost/phpmyadmin>. Harus tampil halaman phpMyAdmin.

![Halaman localhost XAMPP](doc/tutorial_setup_img/37-xampp-localhost-berhasil.png)

*Gambar 6.6 — Halaman `http://localhost` berhasil dimuat setelah Apache dan MySQL berjalan.*

### 6.4 Siapkan database `hello_monday_db`

Ada dua cara; pilih salah satu:

- **Cara A — biarkan Prisma membuatnya (disarankan).** Perintah `npm run db:migrate` di Bagian 8
  akan membuat database otomatis karena user `root` XAMPP punya hak penuh.
- **Cara B — buat manual lewat phpMyAdmin.** Buka <http://localhost/phpmyadmin> → tab
  **Databases** → nama `hello_monday_db` → collation `utf8mb4_unicode_ci` → **Create**.

### 6.5 Password root

XAMPP secara default memberi user `root` **tanpa password**, sehingga `DATABASE_URL` memakai
`mysql://root@127.0.0.1:3306/hello_monday_db`. Jika Anda pernah mengubah password root, catat
password tersebut karena harus ditulis di `.env` pada Bagian 8.

Karakter khusus di password seperti `@`, `:`, atau `/` harus di-URL-encode (misalnya `@`
menjadi `%40`).

---

## 7. Install Google Chrome dan Flutter SDK

### 7.1 Google Chrome

Install Google Chrome dari <https://www.google.com/chrome/>. Flutter Web membutuhkan Chrome
untuk menjalankan aplikasi.

### 7.2 Flutter SDK

1. Buka <https://docs.flutter.dev/get-started/install/windows/web>.
2. Unduh **Flutter SDK** versi **stable** dalam bentuk file `.zip`. Jangan memakai installer
   pihak ketiga.
3. Ekstrak ke `C:\dev\flutter` sehingga file `flutter.bat` berada di
   `C:\dev\flutter\bin\flutter.bat`.
   - Jangan ekstrak ke `C:\Program Files` (butuh hak admin dan path berspasi).
   - Jangan ekstrak ke folder OneDrive atau path yang mengandung spasi.
4. Tambahkan Flutter ke PATH:
   1. Tekan **Win**, ketik `environment`, lalu buka
      **Edit the system environment variables**.
   2. Klik **Environment Variables…**.
   3. Pada bagian **User variables**, pilih **Path**, klik **Edit**.
   4. Klik **New**, isi `C:\dev\flutter\bin`, lalu klik **OK** di semua jendela.
5. Tutup semua PowerShell, buka PowerShell baru, lalu cek versi:

   ```powershell
   flutter --version
   ```

   Run pertama akan mengunduh Dart SDK dan tool lain sehingga bisa memakan beberapa menit.
   Hasil yang diharapkan menampilkan Flutter stable `3.47.3` atau lebih baru dan Dart `3.13.3`
   atau lebih baru.
6. Cek toolchain:

   ```powershell
   flutter doctor
   ```

   Yang penting untuk proyek ini:

   - **Flutter** harus terdeteksi.
   - **Chrome** harus terdeteksi.
   - **Git** harus bisa dipanggil (sudah dipasang di Bagian 3).
   - **Android toolchain**, **Visual Studio**, dan **Android Studio** boleh bertanda `[X]` atau
     `[!]` karena tidak dipakai untuk target Web. Abaikan selama Flutter dan Chrome sudah benar.
7. Aktifkan target web dan cek perangkat:

   ```powershell
   flutter config --enable-web
   flutter devices
   ```

   `flutter devices` harus menampilkan **Chrome (web)**.

Jika muncul `flutter is not recognized`, PATH belum terbaca: pastikan `C:\dev\flutter\bin` ada
di Path user, lalu buka PowerShell baru. Jika `version solving failed` saat mengambil dependency
nanti, perbarui Flutter stable ke versi minimal 3.47.3.

---

## 8. Setup dan jalankan backend

Pastikan **MySQL di XAMPP Control Panel sudah berstatus Running**.

### 8.1 Masuk ke folder backend

Buka PowerShell, lalu jalankan:

```powershell
cd C:\Projects\KerKom_PDT_Project\backend
```

### 8.2 Buat file `.env`

File `.env` tidak ikut repository (di-gitignore), jadi harus dibuat dari `.env.example`:

```powershell
Copy-Item .env.example .env
Get-Content .env
```

Isi default `.env.example`:

| Variabel         | Nilai default                                             | Kegunaan                                   |
| :--------------- | :-------------------------------------------------------- | :----------------------------------------- |
| `DATABASE_URL`   | `mysql://root@127.0.0.1:3306/hello_monday_db`             | Koneksi ke MariaDB XAMPP                   |
| `PORT`           | `3000`                                                    | Port REST API backend                      |
| `JWT_SECRET`     | string acak panjang                                       | Menandatangani token login admin           |
| `ADMIN_EMAIL`    | `admin123`                                                | "Email" login admin                        |
| `ADMIN_PASSWORD` | `87654321`                                                | Password login admin (8–72 byte)           |

Jika password root XAMPP berubah, sesuaikan `DATABASE_URL`, misalnya
`mysql://root:PASSWORD@127.0.0.1:3306/hello_monday_db`. Jika ingin mengganti akun admin,
ubah `ADMIN_EMAIL` dan `ADMIN_PASSWORD` sebelum menjalankan seed. File bisa diedit dengan:

```powershell
notepad .env
```

### 8.3 Install dependency backend

```powershell
npm install
```

Proses ini memasang dependency dan menjalankan `prisma generate` otomatis lewat `postinstall`.
Folder client hasil generate (`prisma/generated/`) memang tidak ikut Git, jadi langkah ini wajib.
Peringatan engine Prisma boleh diabaikan selama proses tidak berakhir dengan `npm error`.

### 8.4 Migrasi database

Pastikan MySQL masih **Running**, lalu jalankan:

```powershell
npm run db:migrate
```

Yang diharapkan:

- Database `hello_monday_db` dibuat otomatis (jika belum ada).
- Tiga migrasi diterapkan: `20261201125659_init`, `20261204090000_add_admin`, dan
  `20261207111930_sync_admin`.
- Output berakhir dengan `Your database is now in sync with your schema` dan
  `Generated Prisma Client`.

### 8.5 Isi data awal (seed)

```powershell
npx prisma db seed
```

Yang diharapkan:

- Empat foto produk disalin dari `..\assets\products\` ke `uploads\products\`.
- Dua produk contoh (`wish-me-luck-tee` dan `i-aint-faking-tee`) ditulis ke database.
- Akun admin dari `.env` dibuat atau diperbarui.
- Output berakhir dengan `seeded 2 products and admin admin123` (sesuai `ADMIN_EMAIL` di `.env`).

Seed aman dijalankan ulang karena produk memakai _upsert_ berdasarkan `slug` dan akun admin
memakai _upsert_ berdasarkan email. Jika `ADMIN_PASSWORD` diubah di `.env`, jalankan ulang
`npx prisma db seed` agar password admin di database ikut diperbarui.

Cek hasil salinan gambar:

```powershell
dir uploads\products
```

Harus ada 4 file `.jpeg`.

### 8.6 Jalankan API

```powershell
npm run dev
```

Biarkan jendela PowerShell ini terbuka. Log yang benar:

```text
Server is running on http://localhost:3000
```

Jangan set `NODE_ENV=production` di mesin lokal: CORS dan penyajian `/uploads` hanya aktif saat
mode development.

### 8.7 Uji backend

Buka **PowerShell kedua** (jendela backend tetap berjalan), lalu jalankan:

```powershell
curl.exe -s http://localhost:3000/api/products
```

Hasilnya harus berupa array JSON berisi dua produk `wish-me-luck-tee` dan `i-aint-faking-tee`,
dengan `price` `149000`, `sizes` berupa array, dan `images` berupa path `/uploads/...`.

Cek gambar produk:

```powershell
curl.exe -I http://localhost:3000/uploads/products/wish-me-luck-tee-front.jpeg
```

Harus muncul `HTTP/1.1 200 OK` dengan `Content-Type: image/jpeg`.

> `curl` di PowerShell adalah alias `Invoke-WebRequest`. Selalu tulis `curl.exe` agar perintah
> di panduan ini bekerja apa adanya.

---

## 9. Jalankan aplikasi Flutter Web

Buka **PowerShell ketiga**, masuk ke folder `app`, lalu jalankan:

```powershell
cd C:\Projects\KerKom_PDT_Project\app
flutter pub get
flutter run -d chrome
```

- `flutter pub get` harus berakhir dengan `Got dependencies!`.
- `flutter run -d chrome` pertama kali bisa memakan waktu 1–3 menit. Chrome akan terbuka dan
  memuat aplikasi.
- Jangan tutup jendela backend. Build debug otomatis memakai API di `http://localhost:3000`
  sehingga tidak perlu `--dart-define`.
- Alamat aplikasi biasanya `http://localhost:<port>` dengan routing memakai `#`
  (contoh `http://localhost:54321/#/katalog`).

### 9.1 Yang harus terlihat

| Halaman        | Alamat                            | Yang harus terlihat                                                      |
| :------------- | :-------------------------------- | :----------------------------------------------------------------------- |
| Landing        | `/#/`                             | Halaman Hello Monday tampil lengkap dengan navbar dan footer             |
| Katalog        | `/#/katalog`                      | Dua produk seed `Wish Me Luck Tee` dan `I Ain't Faking Tee` beserta gambar |
| Detail produk  | `/#/produk/wish-me-luck-tee`      | Halaman detail produk `wish-me-luck-tee`                                 |
| Login admin    | `/#/admin` → `/#/admin/login`     | Diarahkan ke login; masuk dengan `admin123` / `87654321` membuka dashboard |
| Produk admin   | `/#/admin/produk`                 | Daftar produk setelah login                                              |

Catatan login admin: kolom **Email Address** diisi `admin123` (nilai `ADMIN_EMAIL` di `.env`),
bukan alamat email biasa. Jika `ADMIN_EMAIL`/`ADMIN_PASSWORD` sudah diubah di `.env`, gunakan
nilai baru tersebut.

Refresh halaman `/#/katalog` aman karena routing memakai `#`. Path tanpa `#` (misalnya
`/katalog`) akan 404 di server development Flutter — itu bukan bug.

### 9.2 Menghentikan aplikasi

- Tekan `Ctrl+C` di PowerShell ketiga untuk menghentikan Flutter.
- Tekan `Ctrl+C` di PowerShell backend untuk menghentikan API.
- Klik **Stop** pada baris **MySQL** di XAMPP Control Panel.

---

## 10. Checklist setup berhasil

- [ ] `git --version`, `node -v`, `npm -v`, dan `flutter --version` keluar nomor versi.
- [ ] `flutter doctor` mendeteksi Flutter dan Chrome.
- [ ] `flutter devices` menampilkan `Chrome (web)`.
- [ ] MySQL di XAMPP Control Panel berstatus **Running** (port `3306`).
- [ ] File `backend\.env` sudah ada (hasil salinan `.env.example`).
- [ ] `npm install` selesai tanpa `npm error`.
- [ ] `npm run db:migrate` melaporkan schema in sync (tiga migrasi diterapkan).
- [ ] `npx prisma db seed` mencetak `seeded 2 products and admin admin123`.
- [ ] `npm run dev` mencetak `Server is running on http://localhost:3000`.
- [ ] `curl.exe -s http://localhost:3000/api/products` mengembalikan 2 produk.
- [ ] `curl.exe -I http://localhost:3000/uploads/products/wish-me-luck-tee-front.jpeg`
      mengembalikan `200 OK`.
- [ ] `flutter pub get` berakhir `Got dependencies!`.
- [ ] `flutter run -d chrome` membuka aplikasi, katalog menampilkan 2 produk, dan login admin
      `admin123` / `87654321` berhasil.

---

## 11. Mengatasi konflik dan masalah migrasi Prisma

Semua perintah di bagian ini dijalankan dari folder `backend` dengan MySQL XAMPP
berstatus **Running**:

```powershell
cd C:\Projects\KerKom_PDT_Project\backend
npx prisma migrate status
```

`migrate status` hanya membaca kondisi database dan menunjukkan migrasi mana yang sudah
diterapkan, belum, atau gagal. Proyek ini punya tiga migrasi:

- `20261201125659_init`
- `20261204090000_add_admin`
- `20261207111930_sync_admin`

Aturan aman sebelum mengubah apa pun:

- Perubahan skema dilakukan dengan mengedit `prisma/schema.prisma`, lalu membuat migrasi lewat
  `npx prisma migrate dev --name nama_perubahan`. Jangan mengubah tabel langsung lewat phpMyAdmin
  dan jangan mengedit file di `prisma/migrations/` secara manual, karena database dan riwayat
  migrasi akan tidak cocok.
- `npx prisma migrate reset` **menghapus seluruh isi database `hello_monday_db`**. Hanya lakukan
  pada database development lokal. Jika ada data penting, ekspor dulu lewat phpMyAdmin
  (**Export**) atau jangan di-reset.
- Jangan memakai `npx prisma db push` di proyek ini karena melewati riwayat migrasi.

### 11.1 Migrasi gagal di tengah jalan (`P3018` / `P3009`)

Gejala: muncul `P3018` (migrasi gagal dijalankan, biasanya disertai pesan SQL dari MariaDB),
lalu percobaan berikutnya muncul `P3009: migrate found failed migrations in the target
database`. Penyebab umum: MySQL mati di tengah proses, SQL bentrok (tabel/kolom sudah ada,
foreign key gagal, data duplikat untuk kolom unik), atau migrasi dijalankan ke database yang
isinya tidak cocok.

Langkah perbaikan:

1. Pastikan MySQL di XAMPP Control Panel **Running**.
2. Cari nama migrasi yang gagal:
   ```powershell
   npx prisma migrate status
   ```
   Migrasi yang gagal ditandai _failed_, misalnya `20261207111930_sync_admin`. Gunakan nama
   yang benar-benar muncul di output Anda untuk contoh di bawah.
3. Perbaiki dulu penyebab error-nya:
   - Data duplikat atau kolom kosong: rapikan datanya lewat phpMyAdmin.
   - Tabel/kolom sudah dibuat manual: hapus objek manual tersebut, atau lakukan reset di 11.2.
4. Tandai nasib migrasi yang gagal (pilih **salah satu**):
   - Jika perubahan migrasi belum sempat masuk ke database, tandai dibatalkan lalu jalankan ulang:
     ```powershell
     npx prisma migrate resolve --rolled-back 20261207111930_sync_admin
     npm run db:migrate
     ```
   - Jika Anda sudah memperbaiki database manual sehingga isinya sudah sama persis dengan
     migrasi itu, tandai sudah diterapkan:
     ```powershell
     npx prisma migrate resolve --applied 20261207111930_sync_admin
     npm run db:migrate
     ```
   - Jika ragu dan database lokal tidak berisi data penting, langsung reset di 11.2.
5. Cek lagi dengan `npx prisma migrate status` sampai semua migrasi berstatus _applied_. Jika
   produk/admin hilang, isi ulang dengan `npx prisma db seed`.

Arti singkat: `--rolled-back` = "anggap migrasi ini belum pernah jalan"; `--applied` = "anggap
migrasi ini sudah jalan" (Prisma tidak menjalankan SQL-nya lagi).

### 11.2 `migrate dev` meminta reset / muncul "drift detected"

Gejala: `Drift detected: Your database schema is not in sync with this migration history` atau
Prisma menanyakan reset database. Artinya isi database berbeda dari yang seharusnya menurut
riwayat migrasi. Penyebab: edit manual di phpMyAdmin, file migrasi diubah setelah diterapkan,
pindah branch Git yang migrasinya berbeda, atau database sisa percobaan sebelumnya.

Perbaikan untuk database development lokal:

```powershell
npx prisma migrate reset
```

Ketik `y` jika diminta konfirmasi. Perintah ini menghapus database, membuat ulang, dan
menerapkan ketiga migrasi dari awal. Setelah itu pulihkan data contoh jika belum ada:

```powershell
npx prisma db seed
dir uploads\products
npm run db:migrate
```

Harus ada 4 file `.jpeg` di `uploads\products`, dan `npm run db:migrate` harus melaporkan
database sudah in sync.

Jika database berisi data penting, **jangan reset**. Ekspor dulu lewat phpMyAdmin, atau minta
bantuan untuk melakukan baseline manual.

### 11.3 `P3005: The database schema is not empty`

Penyebab: database `hello_monday_db` sudah berisi tabel (dibuat manual, hasil import SQL, atau
pernah memakai `db push`) tetapi belum punya tabel riwayat migrasi.

Perbaikan untuk database lokal: buka <http://localhost/phpmyadmin>, pilih database
`hello_monday_db`, hapus (**Drop**) database tersebut, lalu jalankan:

```powershell
npm run db:migrate
npx prisma db seed
```

Langkah Drop menghapus seluruh data di database itu. Untuk database berisi data penting,
jangan di-drop; tandai migrasi sebagai sudah diterapkan dengan `npx prisma migrate resolve
--applied <nama-migrasi>` hanya jika skema database sudah sama persis dengan migrasi tersebut.

### 11.4 `P3014: Prisma Migrate could not create the shadow database`

Penyebab: Prisma membuat database bayangan sementara untuk mengecek migrasi, lalu gagal karena
user database tidak punya izin membuat/menghapus database atau MySQL tidak berjalan.

Perbaikan:

- Pastikan `DATABASE_URL` di `.env` memakai user `root` XAMPP:
  `mysql://root@127.0.0.1:3306/hello_monday_db`.
- Pastikan MySQL XAMPP **Running**.
- Jika password root pernah diubah, sesuaikan `DATABASE_URL` dan URL-encode karakter khusus
  seperti `@` menjadi `%40` (lihat Bagian 6.5).

### 11.5 Konflik migrasi setelah `git pull` atau ganti branch

Gejala: Prisma ingin membuat migrasi dengan nama yang sama, ada folder migrasi ganda, error
checksum, atau migrasi yang tercatat di database tidak ditemukan filenya.

Perbaikan:

- Jangan mengganti nama atau mengedit file `.sql` di `prisma/migrations/` yang sudah diterapkan
  atau sudah di-push ke Git.
- Setelah `git pull` atau pindah branch, jalankan:
  ```powershell
  npm install
  npm run db:migrate
  ```
- Jika file migrasi lokal tidak sengaja berubah, kembalikan dari Git lalu reset database lokal
  bila status migrasi tetap kotor:
  ```powershell
  git restore prisma/migrations
  npx prisma migrate status
  ```
- Saat menambah perubahan skema, beri nama migrasi yang jelas:
  ```powershell
  npx prisma migrate dev --name tambah_kolom_telepon
  ```
- Jangan menyelesaikan konflik folder migrasi dengan menghapus folder milik branch lain di Git.
  Selesaikan konfliknya seperti file biasa, lalu pastikan `prisma/migrations` berisi semua
  migrasi dari kedua sisi.

### 11.6 Error data duplikat saat migrasi (`P2002`)

Gejala: `Unique constraint failed on the fields: (...)` saat migrasi atau seed. Penyebab: data
lama sudah punya nilai unik yang sama (misalnya dua baris dengan email/slug sama) ketika
migrasi menambahkan aturan unik.

Perbaikan: hapus/rapikan data duplikat lewat phpMyAdmin, atau untuk database lokal tanpa data
penting lakukan reset di 11.2 lalu `npx prisma db seed`.

### 11.7 Migrasi macet / database terkunci

Gejala: `migrate dev` menggantung lama, muncul `Lock wait timeout exceeded`, atau
`Table ... is marked as crashed`.

Perbaikan:

1. Hentikan backend (`Ctrl+C` di jendela `npm run dev`), tutup tab phpMyAdmin dan Prisma Studio.
2. Di XAMPP Control Panel, klik **Stop** lalu **Start** pada MySQL.
3. Ulangi `npx prisma migrate status`, lalu `npm run db:migrate`.
4. Jika pesan "marked as crashed" tetap muncul setelah restart, database lokal kemungkinan
   rusak. Lakukan reset (11.2) atau buat ulang database di phpMyAdmin.

### 11.8 Error lain yang sering muncul

| Gejala | Penyebab | Perbaikan |
| :--- | :--- | :--- |
| `Cannot find module .../prisma/generated/...` setelah `git pull`/migrasi | Prisma Client belum digenerate | Jalankan `npx prisma generate` di folder `backend`, lalu restart `npm run dev` |
| Error aneh setelah tidak sengaja upgrade ke Prisma 8 | Prisma 8 butuh MariaDB 10.11+, XAMPP memakai MariaDB 10.4 | Kembalikan dependency proyek: `git restore package.json package-lock.json`, lalu `npm install` |
| `P1001` / `P1000` / `P1003` saat migrasi | MySQL mati, password salah, atau database belum ada | Lihat tabel troubleshooting di Bagian 12 dan Bagian 6 |

---

## 12. Troubleshooting setup

| Gejala                                              | Penyebab                                   | Perbaikan                                                                                                                              |
| :-------------------------------------------------- | :----------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------- |
| `git`, `node`, `npm`, atau `flutter` tidak dikenali | PATH belum terbaca                         | Tutup semua PowerShell, buka baru. Pastikan opsi PATH installer dipilih dan `C:\dev\flutter\bin` ada di Path user                       |
| `npm.ps1 cannot be loaded`                          | Execution policy PowerShell                | Jalankan `Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned` (Bagian 5.4), buka terminal baru                         |
| `flutter doctor` error Git / versi tidak muncul     | Git belum terpasang atau belum di PATH     | Ulangi Bagian 3, buka terminal baru, jalankan `flutter doctor`                                                                         |
| Chrome tidak terdeteksi / tidak terbuka             | Chrome belum terpasang atau tidak terbaca  | Install Chrome dari situs resmi. Jika perlu set `CHROME_EXECUTABLE`, jalankan `setx CHROME_EXECUTABLE "C:\Program Files\Google\Chrome\Application\chrome.exe"` lalu buka terminal baru |
| `P1001: Can't reach database server`                | MySQL belum Start atau port salah          | Klik **Start** pada MySQL di XAMPP; cek `netstat -ano \| findstr :3306`; pastikan port di `DATABASE_URL` benar                             |
| `P1000: Authentication failed`                      | Password root tidak cocok                  | Sesuaikan `DATABASE_URL` di `.env` dengan password root XAMPP (URL-encode karakter khusus)                                             |
| `P1003: Database does not exist`                    | `migrate dev` tidak bisa membuat database  | Buat `hello_monday_db` manual di phpMyAdmin (Bagian 6.4 cara B), lalu ulangi `npm run db:migrate`                                       |
| `EADDRINUSE :3000`                                  | Port API dipakai proses lain               | Tutup prosesnya, atau ubah `PORT` di `.env` **dan** jalankan Flutter dengan `--dart-define=API_BASE_URL=http://localhost:<port-baru>`   |
| `EADDRINUSE :3306` / MySQL XAMPP gagal Start        | Ada MySQL lain (mis. MySQL Installer)      | Hentikan service lain (`services.msc` → MySQL80 → Stop) atau ubah port XAMPP dan `DATABASE_URL`                                        |
| Apache gagal Start (port 80/443 dipakai)            | Port dipakai aplikasi lain (IIS, Skype, dll.) | Apache tidak wajib untuk proyek ini — cukup MySQL. Atau hentikan aplikasi penyita port / ubah port Apache di XAMPP Config              |
| `Cannot find module .../prisma/generated/...`       | Client Prisma belum digenerate             | Jalankan `npx prisma generate` di folder `backend`                                                                                     |
| `XMLHttpRequest error` di browser                   | Backend mati, atau `NODE_ENV=production`   | Jalankan `npm run dev` di backend; hapus setelan `NODE_ENV=production` dari lingkungan PowerShell                                       |
| Gambar produk 404                                   | Seed belum jalan atau backend mati         | Jalankan `npx prisma db seed`, cek `backend\uploads\products\` berisi 4 JPEG, lalu jalankan ulang backend                               |
| `prisma migrate dev` minta reset / drift detected | Database dan riwayat migrasi tidak cocok | Lihat Bagian 11.2. Reset hanya untuk database lokal tanpa data penting |
| `P3018` / `P3009` (migrasi gagal) | Migrasi gagal di tengah jalan | Perbaiki penyebabnya, lalu `npx prisma migrate resolve --rolled-back <nama-migrasi>`; detail di Bagian 11.1 |
| `P3005: The database schema is not empty` | Database sudah berisi tabel tanpa riwayat migrasi | Drop database lokal di phpMyAdmin lalu `npm run db:migrate`; detail di Bagian 11.3 |
| `P3014` shadow database gagal | User database tidak bisa membuat database bayangan | Pakai user `root` XAMPP dan pastikan MySQL Running; detail di Bagian 11.4 |
| Migrasi macet / `Lock wait timeout exceeded` | Backend/phpMyAdmin menahan lock atau MySQL bermasalah | Hentikan backend, restart MySQL di XAMPP, ulangi migrasi; detail di Bagian 11.7 |
| `version solving failed` saat `flutter pub get`     | Flutter terlalu lama                       | Perbarui Flutter stable, minimal 3.47.3                                                                                                |
| Build Flutter lambat / gagal aneh                   | Antivirus memindai build                   | Kecualikan `C:\dev\flutter`, folder proyek, dan `%LOCALAPPDATA%\Pub\Cache` di antivirus                                                 |
| Login admin gagal / seed gagal karena password      | `.env` belum sesuai atau seed belum diulang | Pastikan `ADMIN_EMAIL` dan `ADMIN_PASSWORD` benar (password 8–72 byte), jalankan `npx prisma db seed`, restart `npm run dev`             |
| Refresh `/#/katalog` jadi 404 saat ketik `/katalog`  | Routing development memakai hash           | Gunakan `/#/katalog`; path tanpa `#` baru berlaku setelah deployment                                                                   |
