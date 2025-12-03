import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/produk_model.dart';
import '../utils/api_config.dart';
import 'storage_service.dart';

class ProdukService {
  final StorageService _storage = StorageService();

  // Ambil semua produk dari Laravel API
  Future<List<ProdukModel>> ambilSemuaProduk() async {
    try {
      final token = await _storage.ambilToken();
      
      if (token == null) {
        throw Exception('Token tidak ditemukan, silakan login kembali');
      }

      final response = await http.get(
        Uri.parse(ApiConfig.products),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        
        return data.map((json) => ProdukModel(
          idProduk: json['id'].toString(),
          namaProduk: json['name'] ?? '',
          deskripsi: json['description'] ?? '',
          harga: double.parse(json['price'].toString()),
          gambar: json['image'] ?? '',
        )).toList();
      } else if (response.statusCode == 401) {
        throw Exception('Sesi berakhir, silakan login kembali');
      } else {
        throw Exception('Gagal mengambil data produk');
      }
    } catch (e) {
      print('Error ambil produk: $e');
      return [];
    }
  }

  // Ambil produk by ID dari Laravel API
  Future<ProdukModel?> ambilProdukById(String id) async {
    try {
      final token = await _storage.ambilToken();
      
      if (token == null) {
        throw Exception('Token tidak ditemukan');
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.products}/$id'),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        
        return ProdukModel(
          idProduk: json['id'].toString(),
          namaProduk: json['name'] ?? '',
          deskripsi: json['description'] ?? '',
          harga: double.parse(json['price'].toString()),
          gambar: json['image'] ?? '',
        );
      }
      
      return null;
    } catch (e) {
      print('Error ambil produk by ID: $e');
      return null;
    }
  }

  // Tambah produk baru ke Laravel API
  Future<Map<String, dynamic>> tambahProduk(ProdukModel produk) async {
    try {
      // Validasi
      if (produk.namaProduk.isEmpty) {
        return {
          'sukses': false,
          'pesan': 'Nama produk tidak boleh kosong!',
        };
      }

      if (produk.harga <= 0) {
        return {
          'sukses': false,
          'pesan': 'Harga harus lebih dari 0!',
        };
      }

      final token = await _storage.ambilToken();
      
      if (token == null) {
        return {
          'sukses': false,
          'pesan': 'Token tidak ditemukan, silakan login kembali',
        };
      }

      final response = await http.post(
        Uri.parse(ApiConfig.products),
        headers: ApiConfig.headers(token: token),
        body: jsonEncode({
          'name': produk.namaProduk,
          'description': produk.deskripsi,
          'price': produk.harga,
          'image': produk.gambar,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final json = jsonDecode(response.body);
        
        final produkBaru = ProdukModel(
          idProduk: json['id'].toString(),
          namaProduk: json['name'] ?? '',
          deskripsi: json['description'] ?? '',
          harga: double.parse(json['price'].toString()),
          gambar: json['image'] ?? '',
        );

        return {
          'sukses': true,
          'pesan': 'Produk berhasil ditambahkan!',
          'produk': produkBaru,
        };
      } else {
        return {
          'sukses': false,
          'pesan': 'Gagal menambahkan produk',
        };
      }
    } catch (e) {
      return {
        'sukses': false,
        'pesan': 'Terjadi error: $e',
      };
    }
  }

  // Update produk di Laravel API
  Future<Map<String, dynamic>> updateProduk(ProdukModel produk) async {
    try {
      final token = await _storage.ambilToken();
      
      if (token == null) {
        return {
          'sukses': false,
          'pesan': 'Token tidak ditemukan, silakan login kembali',
        };
      }

      final response = await http.put(
        Uri.parse('${ApiConfig.products}/${produk.idProduk}'),
        headers: ApiConfig.headers(token: token),
        body: jsonEncode({
          'name': produk.namaProduk,
          'description': produk.deskripsi,
          'price': produk.harga,
          'image': produk.gambar,
        }),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        
        final produkUpdate = ProdukModel(
          idProduk: json['id'].toString(),
          namaProduk: json['name'] ?? '',
          deskripsi: json['description'] ?? '',
          harga: double.parse(json['price'].toString()),
          gambar: json['image'] ?? '',
        );

        return {
          'sukses': true,
          'pesan': 'Produk berhasil diupdate!',
          'produk': produkUpdate,
        };
      } else {
        return {
          'sukses': false,
          'pesan': 'Gagal mengupdate produk',
        };
      }
    } catch (e) {
      return {
        'sukses': false,
        'pesan': 'Terjadi error: $e',
      };
    }
  }

  // Hapus produk dari Laravel API
  Future<Map<String, dynamic>> hapusProduk(String idProduk) async {
    try {
      final token = await _storage.ambilToken();
      
      if (token == null) {
        return {
          'sukses': false,
          'pesan': 'Token tidak ditemukan, silakan login kembali',
        };
      }

      final response = await http.delete(
        Uri.parse('${ApiConfig.products}/$idProduk'),
        headers: ApiConfig.headers(token: token),
      );

      if (response.statusCode == 200) {
        return {
          'sukses': true,
          'pesan': 'Produk berhasil dihapus!',
        };
      } else {
        return {
          'sukses': false,
          'pesan': 'Gagal menghapus produk',
        };
      }
    } catch (e) {
      return {
        'sukses': false,
        'pesan': 'Terjadi error: $e',
      };
    }
  }
}
