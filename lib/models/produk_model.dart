class ProdukModel {
  final String idProduk;
  final String namaProduk;
  final String deskripsi;
  final double harga;
  final String gambar;

  ProdukModel({
    required this.idProduk,
    required this.namaProduk,
    required this.deskripsi,
    required this.harga,
    this.gambar = '',
  });


  factory ProdukModel.fromJson(Map<String, dynamic> json) {
    return ProdukModel(
      idProduk: json['id_produk'] as String,
      namaProduk: json['nama_produk'] as String,
      deskripsi: json['deskripsi'] as String,
      harga: (json['harga'] as num).toDouble(),
      gambar: json['gambar'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_produk': idProduk,
      'nama_produk': namaProduk,
      'deskripsi': deskripsi,
      'harga': harga,
      'gambar': gambar,
    };
  }

  ProdukModel copyWith({
    String? idProduk,
    String? namaProduk,
    String? deskripsi,
    double? harga,
    String? gambar,
  }) {
    return ProdukModel(
      idProduk: idProduk ?? this.idProduk,
      namaProduk: namaProduk ?? this.namaProduk,
      deskripsi: deskripsi ?? this.deskripsi,
      harga: harga ?? this.harga,
      gambar: gambar ?? this.gambar,
    );
  }
}
