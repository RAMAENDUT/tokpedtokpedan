import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:file_picker/file_picker.dart';
import '../models/produk_model.dart';
import '../services/produk_service.dart';

// Form tambah atau edit produk
class FormProduk extends StatefulWidget {
  final ProdukModel? produkEdit;

  const FormProduk({
    super.key,
    this.produkEdit,
  });

  @override
  State<FormProduk> createState() => _FormProdukState();
}

class _FormProdukState extends State<FormProduk> {
  final _formKey = GlobalKey<FormState>();
  final _controllerNama = TextEditingController();
  final _controllerDeskripsi = TextEditingController();
  final _controllerHarga = TextEditingController();
  final _controllerGambar = TextEditingController();
  final ProdukService _produkService = ProdukService();
  
  bool _loading = false;
  String? _gambarPath;
  
  // List gambar default
  final List<String> _gambarDefault = [
    'lib/gambar/anya_melfissa.jpg',
    'lib/gambar/kobo_muka_dongo.jpg',
    'lib/gambar/miku_gede.jpg',
    'lib/gambar/miku_kecil.jpg',
  ];

  @override
  void initState() {
    super.initState();
    
    // Jika edit, isi field
    if (widget.produkEdit != null) {
      _controllerNama.text = widget.produkEdit!.namaProduk;
      _controllerDeskripsi.text = widget.produkEdit!.deskripsi;
      _controllerHarga.text = widget.produkEdit!.harga.toStringAsFixed(0);
      _gambarPath = widget.produkEdit!.gambar;
      _controllerGambar.text = _gambarPath ?? '';
    }
  }

  @override
  void dispose() {
    _controllerNama.dispose();
    _controllerDeskripsi.dispose();
    _controllerHarga.dispose();
    _controllerGambar.dispose();
    super.dispose();
  }

  bool get _isEdit => widget.produkEdit != null;

  Future<void> _pilihGambar() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _gambarPath = result.files.first.path ?? '';
          _controllerGambar.text = _gambarPath ?? '';
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error memilih gambar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _simpanProduk() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Validasi gambar
    String gambarFinal = _gambarPath ?? _controllerGambar.text.trim();
    if (gambarFinal.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih gambar atau masukkan URL gambar!'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _loading = true;
    });

    final produk = ProdukModel(
      idProduk: _isEdit ? widget.produkEdit!.idProduk : '',
      namaProduk: _controllerNama.text.trim(),
      deskripsi: _controllerDeskripsi.text.trim(),
      harga: double.parse(_controllerHarga.text.replaceAll('.', '')),
      gambar: gambarFinal,
    );

    final hasil = _isEdit
        ? await _produkService.updateProduk(produk)
        : await _produkService.tambahProduk(produk);

    if (!mounted) return;

    setState(() {
      _loading = false;
    });

    if (hasil['sukses']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(hasil['pesan']),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(hasil['pesan']),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildPreviewGambar() {
    if (_gambarPath == null && _controllerGambar.text.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[400]!),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.image, size: 60, color: Colors.grey),
              SizedBox(height: 8),
              Text('Belum ada gambar dipilih'),
            ],
          ),
        ),
      );
    }

    String imagePath = _gambarPath ?? _controllerGambar.text.trim();
    
    return Container(
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF4CAF50), width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: _buildImageWidget(imagePath),
      ),
    );
  }

  Widget _buildImageWidget(String path) {
    // Jika URL
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildErrorImage();
        },
      );
    }
    
    // Jika path lokal asset
    if (path.startsWith('lib/')) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildErrorImage();
        },
      );
    }
    
    // Jika path file system
    if (!kIsWeb && File(path).existsSync()) {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildErrorImage();
        },
      );
    }
    
    return _buildErrorImage();
  }

  Widget _buildErrorImage() {
    return Container(
      color: Colors.grey[300],
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.broken_image, size: 50, color: Colors.grey),
            SizedBox(height: 8),
            Text('Gambar tidak dapat dimuat'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFC8E6C9),
      appBar: AppBar(
        title: Text(
          _isEdit ? '📝 Edit Produk' : '➕ Tambah Produk',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF4CAF50),
        elevation: 2,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Info header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      color: Colors.white,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _isEdit
                            ? 'Edit informasi produk'
                            : 'Isi formulir untuk menambah produk baru',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Input Nama
              const Text(
                'Nama Produk:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _controllerNama,
                decoration: InputDecoration(
                  hintText: 'Masukkan nama produk',
                  prefixIcon: const Icon(Icons.shopping_bag, color: Color(0xFF4CAF50)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFFC8E6C9),
                      width: 2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF4CAF50),
                      width: 2,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama produk tidak boleh kosong!';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 20),
              
              // Input Deskripsi
              const Text(
                'Deskripsi:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _controllerDeskripsi,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Deskripsikan produk Anda',
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 60),
                    child: Icon(Icons.description, color: Color(0xFF4CAF50)),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFFC8E6C9),
                      width: 2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF4CAF50),
                      width: 2,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Deskripsi tidak boleh kosong!';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 20),
              
              // Input Harga
              const Text(
                'Harga (Rp):',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _controllerHarga,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Contoh: 150000',
                  prefixIcon: const Icon(Icons.attach_money, color: Color(0xFF4CAF50)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFFC8E6C9),
                      width: 2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF4CAF50),
                      width: 2,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Harga tidak boleh kosong!';
                  }
                  final harga = double.tryParse(value.replaceAll('.', ''));
                  if (harga == null || harga <= 0) {
                    return 'Harga harus angka valid dan lebih dari 0!';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 24),
              
              // Section Gambar
              const Text(
                'Gambar Produk:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                ),
              ),
              const SizedBox(height: 12),
              
              // Preview gambar
              _buildPreviewGambar(),
              
              const SizedBox(height: 12),
              
              // Tombol pilih gambar
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _pilihGambar,
                      icon: const Icon(Icons.folder_open),
                      label: const Text('Pilih dari Folder'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2196F3),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Input URL manual
              TextFormField(
                controller: _controllerGambar,
                decoration: InputDecoration(
                  labelText: 'Atau masukkan URL/Path gambar',
                  hintText: 'https://... atau lib/gambar/...',
                  prefixIcon: const Icon(Icons.link, color: Color(0xFF4CAF50)),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFFC8E6C9),
                      width: 2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFF4CAF50),
                      width: 2,
                    ),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _gambarPath = value;
                  });
                },
              ),
              
              const SizedBox(height: 16),
              
              // Grid gambar default
              const Text(
                'Atau pilih dari gambar default:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2E7D32),
                ),
              ),
              const SizedBox(height: 8),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1,
                ),
                itemCount: _gambarDefault.length,
                itemBuilder: (context, index) {
                  final gambar = _gambarDefault[index];
                  final terpilih = _gambarPath == gambar;
                  
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _gambarPath = gambar;
                        _controllerGambar.text = gambar;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: terpilih
                              ? const Color(0xFF4CAF50)
                              : const Color(0xFFC8E6C9),
                          width: terpilih ? 3 : 2,
                        ),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.asset(
                              gambar,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[300],
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    size: 20,
                                    color: Colors.grey,
                                  ),
                                );
                              },
                            ),
                          ),
                          if (terpilih)
                            Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF4CAF50).withOpacity(0.3),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.check_circle,
                                  size: 30,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              
              const SizedBox(height: 32),
              
              // Tombol Simpan
              ElevatedButton(
                onPressed: _loading ? null : _simpanProduk,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
                child: _loading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _isEdit ? Icons.save : Icons.add_shopping_cart,
                            size: 24,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isEdit ? 'Update Produk' : 'Tambah Produk',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
              
              const SizedBox(height: 16),
              
              // Tombol Batal
              OutlinedButton(
                onPressed: _loading
                    ? null
                    : () => Navigator.of(context).pop(false),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: const BorderSide(
                    color: Color(0xFF4CAF50),
                    width: 2,
                  ),
                ),
                child: const Text(
                  'Batal',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4CAF50),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
