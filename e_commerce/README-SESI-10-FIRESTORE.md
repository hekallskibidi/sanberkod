# StrideStore — Sesi 10 Cloud Firestore

Patch ini dibuat berdasarkan branch `tugas-sesi-09` dan instruksi tugas Sesi 10.
Ekstrak dari root repository `sanberkod` agar path `e_commerce/...` menyatu dengan project.

## File yang ditambahkan atau diganti

- `e_commerce/pubspec.yaml` — menambahkan `cloud_firestore: ^7.1.0`.
- `e_commerce/lib/main.dart` — inisialisasi data locale `id_ID` sebelum Firebase/UI.
- `e_commerce/lib/app/data/models/order_model.dart` — model invoice dan item transaksi, termasuk parser `Timestamp` defensif.
- `e_commerce/lib/app/modules/checkout/controllers/checkout_controller.dart` — mengganti simulasi bayar dengan penulisan dokumen Firestore; Cart Hive baru dikosongkan setelah write berhasil.
- `e_commerce/lib/app/modules/orders/controllers/orders_controller.dart` — listener `snapshots()` yang difilter per `userId`, sorting lokal, status filter, dan cancel subscription.
- `e_commerce/lib/app/modules/orders/views/orders_view.dart` — daftar invoice real-time, status tabs, empty state, rincian barang, dan format tanggal/rupiah.
- `e_commerce/firestore.rules` — contoh aturan berbasis UID agar pembeli hanya membaca/membuat pesanan miliknya.
- `e_commerce/test/app/data/models/order_model_test.dart` — unit test mapping model.

File Firebase milik project (seperti `firebase_options.dart` dan `google-services.json`) tidak disertakan dan tidak ditimpa.

## 1. Buat branch Sesi 10

Dari root repository:

```cmd
git status --short
git switch tugas-sesi-09
git pull origin tugas-sesi-09
git switch -c tugas-sesi-10
```

Pastikan working tree tidak memiliki perubahan lokal yang belum diamankan sebelum berpindah branch. Jangan memakai `git reset --hard` atau `git clean` untuk memaksa perpindahan.

## 2. Pasang patch

Ekstrak ZIP ini ke root repository, misalnya:

```text
C:\Projects\stridestore
```

Pilih merge/replace untuk file yang sama. Struktur archive dimulai dengan `e_commerce/`.

## 3. Aktifkan Cloud Firestore

1. Buka Firebase Console dan pilih project `Stridesore` (`stridesore-49a2c`).
2. Buka **Build → Firestore Database → Create database**.
3. Pilih region `asia-southeast2` (Jakarta) jika tersedia; alternatif yang disarankan pada materi adalah `asia-southeast1` (Singapore).
4. Ikuti instruksi Sesi 10 untuk membuat database dalam Test Mode saat praktik kelas.
5. Test Mode membuka akses baca/tulis sementara. Karena dokumen orders berisi nama, nomor telepon, dan alamat, gunakan data dummy untuk demo. Jangan simpan data pribadi nyata saat rules masih terbuka.
6. Setelah database terbentuk, buka tab **Rules** dan pertimbangkan publish aturan pada `firestore.rules` agar user hanya dapat membaca/membuat dokumen dengan `userId` miliknya. Aplikasi sudah memakai query `where('userId', isEqualTo: currentUserId)`.

Tidak perlu membuat collection `orders` manual. Dokumen pertama dari checkout akan membuat collection secara otomatis.

## 4. Ambil dependency dan verifikasi lokal

Dari `e_commerce`:

```cmd
cd /d C:\Projects\stridestore\e_commerce
flutter pub get
dart format lib/main.dart lib/app/data/models/order_model.dart lib/app/modules/checkout/controllers/checkout_controller.dart lib/app/modules/orders/controllers/orders_controller.dart lib/app/modules/orders/views/orders_view.dart test/app/data/models/order_model_test.dart
flutter analyze
flutter test
flutter run -d chrome --web-port=7357
```

`pubspec.lock` akan diperbarui oleh `flutter pub get`; file lock tidak dipaksakan dari patch ini.

## 5. Alur data

Saat pengguna login menekan **Bayar Sekarang**:

1. Controller memastikan Firebase user tersedia dan form/cart valid.
2. Snapshot item cart (product ID/nama/gambar/ukuran/harga/kuantitas/subtotal), penerima, nomor telepon, alamat, catatan, kurir, estimasi, metode bayar, kupon, rincian biaya, status, dan waktu dibuat dimasukkan ke `OrderModel`.
3. Dokumen unik ditulis ke `orders/{documentId}`.
4. Hanya setelah penulisan Firestore berhasil, Hive Cart dikosongkan.
5. Snackbar sukses muncul dan aplikasi pindah ke `Routes.ORDERS`.

OrdersController membuka query:

```dart
FirebaseFirestore.instance
  .collection('orders')
  .where('userId', isEqualTo: currentUserId)
  .snapshots()
```

Pesanan diurutkan secara lokal (terbaru dahulu) supaya query hanya membutuhkan filter `where` dan tidak meminta composite index `orderBy`.

## 6. Manual test sesuai tugas

1. **Empty state:** login dengan akun yang belum punya order → buka Pesanan → tampil `Belum Ada Pesanan` dan tombol `Mulai Belanja`.
2. **Checkout nyata:** tambah produk dan size ke Cart → Checkout → isi nama, telepon, alamat → pilih kurir/payment → tekan `Bayar Sekarang`.
3. **Verifikasi Cloud:** harus muncul snackbar sukses, Cart kosong, dan Orders terbuka. Firebase Console → Firestore → collection `orders` harus berisi dokumen dengan `userId`, `recipientName`, `recipientPhone`, `shippingAddress`, `courier`, `paymentMethod`, `items`, rincian biaya, `grandTotal`, `status`, dan `createdAt` Timestamp.
4. **Real-time:** biarkan Orders terbuka, buat order lain dari sesi aplikasi kedua dengan UID yang sama; kartu baru harus muncul tanpa reload. Mengubah status dokumen di Console juga harus tercermin otomatis.
5. **Filter:** Semua dan Selesai menampilkan order baru (status default `Selesai`); Diproses dan Dikirim menampilkan empty state bila belum ada order pada status tersebut.
6. **Privasi:** login dengan akun Firebase kedua; akun kedua tidak boleh melihat pesanan UID pertama.

## Catatan implementasi

- Status awal transaksi menggunakan `Selesai`, mengikuti instruksi Sesi 10.
- Write Firestore gagal → Cart tidak dikosongkan.
- Parser `OrderModel` menerima `Timestamp`, `DateTime`, atau ISO String.
- `onClose()` membatalkan `StreamSubscription` untuk mencegah listener tertinggal.
- Unit test model disertakan, tetapi perlu dijalankan di komputer yang memiliki Flutter SDK.
