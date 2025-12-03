# 🎌 AniMarket - Toko Anime Paling Murah! 🎌

Aplikasi marketplace anime nyeleneh dengan bahasa gaul yang bikin ngakak! 😂

## 🎯 Fitur Aplikasi

### 🔐 Autentikasi
1. **Register** - Daftar bocil baru dengan GIF lucu
   - Dialog: "buruan register nyet" & "barang disini murmer semua kok asli"
   - Form: Nama, Email, Password
   
2. **Login** - Masuk ke akun dengan GIF lucu
   - Dialog: "buruan login nyet" & "cepat habiskan duit mu disini"
   - Form: Email, Password

### 🛒 Fitur Barang
3. **Etalase Barang** - Tampilan semua produk
   - Grid view dengan gambar kece
   - Harga murmer
   - Tombol edit & hapus
   
4. **Detail Barang** - Info lengkap produk
   - Gambar besar
   - Deskripsi menarik
   - Info tambahan (gratis ongkir, garansi, dll)
   - Tombol beli & edit

5. **Tambah/Edit Barang** - CRUD produk
   - Input nama, deskripsi, harga
   - Pilih gambar dari 4 pilihan yang tersedia
   - Validasi form

## 🎨 Produk Yang Ada

1. **Anya Melfissa Figure** - Rp 250.000
2. **Kobo Kanaeru Dongo Face Plushie** - Rp 180.000
3. **Hatsune Miku Mega Figure XL** - Rp 450.000
4. **Hatsune Miku Mini Figure Cute** - Rp 95.000

## 🚀 Cara Jalanin Aplikasi

1. Install dependencies:
```bash
flutter pub get
```

2. Jalankan aplikasi:
```bash
flutter run
```

3. Pilih device (Android/iOS/Web/Desktop)

## 📁 Struktur Folder

```
lib/
├── main.dart                      # Entry point & splash screen
├── models/
│   ├── bocil_user.dart           # Model user
│   └── barang_jualanku.dart      # Model produk
├── services/
│   ├── lemari_rahasia.dart       # SharedPreferences service
│   ├── penjaga_pintu.dart        # Auth service (login/register)
│   └── toko_barang_cuy.dart      # CRUD produk service
├── pages/
│   ├── halaman_login.dart        # Halaman login
│   ├── halaman_daftar_bocil.dart # Halaman register
│   ├── etalase_barang.dart       # List produk
│   ├── detail_barang.dart        # Detail produk
│   └── form_jual_barang.dart     # Form tambah/edit produk
└── gambar/
    ├── anya_melfissa.jpg
    ├── kobo_muka_dongo.jpg
    ├── miku_gede.jpg
    └── miku_kecil.jpg
```

## 💡 Keunikan Aplikasi

- **Naming nyeleneh**: Semua class, variable, function pake bahasa Indonesia gaul
- **Dialog lucu**: GIF dengan karakter yang ngobrol lucu
- **UI colorful**: Setiap halaman punya warna tema sendiri
- **Offline-first**: Semua data disimpen lokal pake SharedPreferences
- **Responsive**: UI yang enak diliat di semua ukuran layar

## 🎭 Contoh Naming Nyeleneh

- `BocilUser` - Model user
- `BarangJualanku` - Model produk
- `LemariRahasia` - Storage service
- `PenjagaPintu` - Auth service
- `TokoBarangCuy` - Product service
- `daftarinBocilBaru()` - Function register
- `kaboorLogout()` - Function logout
- `apusBarangCuy()` - Function delete product

## 📝 Catatan

Ini aplikasi demo offline, jadi semua data cuma disimpen lokal. Kalo mau production, tinggal ganti service nya buat hit API backend beneran.

Selamat ngoding dan semoga bikin ngakak! 😄
