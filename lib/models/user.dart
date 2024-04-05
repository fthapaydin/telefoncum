class User {
  String name;
  String surname;
  String email;
  String username;
  String telephone;
  String? role;

  User({
    required this.name,
    required this.surname,
    required this.email,
    required this.username,
    required this.telephone,
    this.role,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      name: json['name'],
      surname: json['surname'],
      email: json['email'],
      username: json['username'],
      telephone: json['telephone'],
      role: json['role'],
    );
  }

}
