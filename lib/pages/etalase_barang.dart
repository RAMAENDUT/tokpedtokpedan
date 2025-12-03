import 'package:flutter/material.dart';
import '../models/produk_model.dart';
import '../services/produk_service.dart';
import '../services/storage_service.dart';
import '../helpers/format_helper.dart';
import 'detail_produk.dart';
import 'form_produk.dart';
import 'halaman_login.dart';

// Halaman daftar produk
class EtalaseBarang extends StatefulWidget {
  const EtalaseBarang({super.key});

  @override
  State<EtalaseBarang> createState() => _StateEtalaseBarang();
}

class _StateEtalaseBarang extends State<EtalaseBarang> {
  final ProdukService _produkService = ProdukService();
  final StorageService _storage = StorageService();
  List<ProdukModel> _daftarProduk = [];
  bool _loading = true;
  String? _namaUser;

  @override
  void initState() {
    super.initState();
    _muatSemuaProduk();
    _muatNamaUser();
  }

  Future<void> _muatNamaUser() async {
    final nama = await _storage.ambilNama();
    if (mounted) {
      setState(() {
        _namaUser = nama ?? 'User';
      });
    }
  }

  Future<void> _muatSemuaProduk() async {
    setState(() {
      _loading = true;
    });

    final produkList = await _produkService.ambilSemuaProduk();
    
    if (mounted) {
      setState(() {
        _daftarProduk = produkList;
        _loading = false;
      });
    }
  }

  Future<void> _prosesLogout() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout Beneran?'),
        content: const Text('Lu yakin mau logout? Nanti ga bisa liat barang kece lagi loh!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batalin'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Iya, Logout!'),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      await _storage.logout();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HalamanLogin()),
          (route) => false,
        );
      }
    }
  }

  Future<void> _hapusProduk(String idProduk, String namaProduk) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Barang?'),
        content: Text('Lu yakin mau hapus "$namaProduk"? Ga bisa dibalikin loh!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Gajadi'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus!'),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      final hasil = await _produkService.hapusProduk(idProduk);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(hasil['pesan']),
            backgroundColor: hasil['sukses'] ? Colors.green : Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );

        if (hasil['sukses']) {
          _muatSemuaProduk();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF9C4),
      appBar: AppBar(
        title: const Text(
          '🛒 AniMarket 🛒',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFFFEB3B),
        elevation: 2,
        actions: [
          if (_namaUser != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  'Hai, $_namaUser!',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _prosesLogout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFFA000)),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Lagi muat barang nih, tunggu bentar ya...',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          : _daftarProduk.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 80,
                        color: Colors.grey,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Waduh, barang lagi kosong nih!',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Tambah barang dulu dong biar ada dagangan!',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () async {
                          final hasilTambah = await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const FormProduk(),
                            ),
                          );
                          if (hasilTambah == true) {
                            _muatSemuaProduk();
                          }
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Tambah Barang'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFEB3B),
                          foregroundColor: Colors.black87,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _muatSemuaProduk,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.65,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _daftarProduk.length,
                    itemBuilder: (context, index) {
                      final produk = _daftarProduk[index];
                      return _buildKartuProduk(produk);
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final hasilTambah = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const FormProduk(),
            ),
          );
          if (hasilTambah == true) {
            _muatSemuaProduk();
          }
        },
        backgroundColor: const Color.fromARGB(255, 69, 135, 227),
        foregroundColor: Colors.black87,
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text(
          'Jualan Baru',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildKartuProduk(ProdukModel produk) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () async {
          final hasilDetail = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => DetailProduk(produk: produk),
            ),
          );
          if (hasilDetail == true) {
            _muatSemuaProduk();
          }
        },
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Gambar produk
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: produk.gambar.isNotEmpty
                    ? Image.asset(
                        produk.gambar,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: const Icon(
                              Icons.image_not_supported,
                              size: 50,
                              color: Colors.grey,
                            ),
                          );
                        },
                      )
                    : Container(
                        color: Colors.grey[300],
                        child: const Icon(
                          Icons.image,
                          size: 50,
                          color: Colors.grey,
                        ),
                      ),
              ),
            ),
            
            // Info produk
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nama produk
                    Text(
                      produk.namaProduk,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    const Spacer(),
                    
                    // Harga
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 53, 119, 158),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        FormatHelper.formatHarga(produk.harga),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Tombol aksi
                    Row(
                      children: [
                        Expanded(
                          child: IconButton(
                            onPressed: () async {
                              final hasilEdit = await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => FormProduk(produkEdit: produk),
                                ),
                              );
                              if (hasilEdit == true) {
                                _muatSemuaProduk();
                              }
                            },
                            icon: const Icon(Icons.edit, size: 20),
                            color: Colors.blue,
                            tooltip: 'Edit',
                            padding: EdgeInsets.zero,
                          ),
                        ),
                        Expanded(
                          child: IconButton(
                            onPressed: () => _hapusProduk(
                              produk.idProduk,
                              produk.namaProduk,
                            ),
                            icon: const Icon(Icons.delete, size: 20),
                            color: Colors.red,
                            tooltip: 'Hapus',
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
