class FormatHelper {
  static String formatHarga(double harga) {
    String hargaString = harga.toStringAsFixed(0);
    String hasil = '';
    int counter = 0;
    
    for (int i = hargaString.length - 1; i >= 0; i--) {
      if (counter == 3) {
        hasil = '.$hasil';
        counter = 0;
      }
      hasil = hargaString[i] + hasil;
      counter++;
    }
    
    return 'Rp $hasil';
  }
  
  static double parseHarga(String hargaString) {
    String cleaned = hargaString.replaceAll('Rp', '')
                                 .replaceAll('.', '')
                                 .replaceAll(' ', '')
                                 .trim();
    return double.tryParse(cleaned) ?? 0.0;
  }
}
