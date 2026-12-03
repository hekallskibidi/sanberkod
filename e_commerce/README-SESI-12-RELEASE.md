# StrideStore — Sesi 12 Release Packaging

Patch ini menyiapkan konfigurasi branding launcher, nama aplikasi, dan Android release packaging untuk proyek Flutter StrideStore.

> Catatan branding: modul bootcamp menggunakan nama contoh KicksStore. Patch ini mempertahankan nama StrideStore yang sudah digunakan oleh repository dan antarmuka proyek. Ubah `StrideStore` menjadi `KicksStore` pada konfigurasi native bila instruksi pengumpulan secara eksplisit mewajibkan nama tersebut.

## 1. Prasyarat

- Flutter SDK yang sesuai dengan proyek.
- Android SDK dan Android Command-line Tools yang berfungsi.
- JDK yang kompatibel dengan versi Gradle proyek.
- Jalankan command dari folder `e_commerce`.

## 2. Install dependency dan generate launcher icons

```powershell
flutter pub get
dart run flutter_launcher_icons
```

Generator menyiapkan resource launcher Android dan asset catalog iOS.

## 3. Validasi

```powershell
flutter analyze
flutter test
```

Perbaiki test yang gagal berdasarkan implementasi aplikasi aktual; jangan menonaktifkan atau mengosongkan test hanya agar perintah lolos.

## 4. Build APK terpisah per ABI

```powershell
flutter build apk --split-per-abi
```

Output yang diharapkan:

- `build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk`
- `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`
- `build/app/outputs/flutter-apk/app-x86_64-release.apk`

Pilih APK berdasarkan ABI perangkat target. Kebanyakan perangkat Android modern menggunakan ARM64, tetapi verifikasi perangkat sebelum memilih.

## 5. Instalasi dan pengujian

Salin APK ke perangkat Android, lalu instal melalui file manager. Aktifkan izin instalasi untuk sumber yang digunakan hanya bila Android memintanya dan pastikan file berasal dari build proyek sendiri.

Uji ikon dan nama aplikasi, cold start, autentikasi, katalog, pencarian, filter, cart, selective checkout, wishlist, offline cache, dan sinkronisasi ketika koneksi kembali.

## 6. Signing

Konfigurasi saat ini menggunakan debug signing untuk demonstrasi/kelas. Ini bukan konfigurasi signing yang disarankan untuk rilis komersial atau Google Play. Sebelum publikasi, buat release keystore privat, simpan password dan file keystore di luar repository, konfigurasi signing yang aman, serta aktifkan Play App Signing sesuai kebutuhan.

## 7. Git

Periksa perubahan sebelum staging. Jangan memasukkan keystore, `key.properties`, password, atau secret ke repository. Stage hanya file Tugas 12 yang memang dimaksudkan untuk dikumpulkan.
