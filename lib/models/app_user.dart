/// Utilisateur de l'application (document de la collection `users`).
/// L'identifiant du document Firestore est le login.
class AppUser {
  final String login;
  final String password;
  final String birthday;
  final String address;
  final String postalCode;
  final String city;

  const AppUser({
    required this.login,
    required this.password,
    this.birthday = '',
    this.address = '',
    this.postalCode = '',
    this.city = '',
  });

  factory AppUser.fromMap(String login, Map<String, dynamic> data) {
    return AppUser(
      login: login,
      password: (data['password'] ?? '').toString(),
      birthday: (data['birthday'] ?? '').toString(),
      address: (data['address'] ?? '').toString(),
      postalCode: (data['postalCode'] ?? '').toString(),
      city: (data['city'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() => {
        'password': password,
        'birthday': birthday,
        'address': address,
        'postalCode': postalCode,
        'city': city,
      };
}
