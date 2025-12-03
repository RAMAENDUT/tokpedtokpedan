// Model untuk data user
class UserModel {
  final String idUser;
  final String nama;
  final String email;
  final String password;

  UserModel({
    required this.idUser,
    required this.nama,
    required this.email,
    required this.password,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      idUser: json['id_user'] as String,
      nama: json['nama'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_user': idUser,
      'nama': nama,
      'email': email,
      'password': password,
    };
  }
}
