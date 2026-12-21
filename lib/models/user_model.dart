class UserModel {
  final String uid;
  final String name;
  final String email;
  final String pharmacyName;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.pharmacyName,
  });

  factory UserModel.fromMap(String uid, Map<String, dynamic> data) {
    return UserModel(
      uid: uid,
      name: data['name']?.toString() ?? '',
      email: data['email']?.toString() ?? '',
      pharmacyName: data['pharmacyName']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'pharmacyName': pharmacyName,
      };

  bool get isComplete => name.trim().isNotEmpty &&
      pharmacyName.trim().isNotEmpty && email.trim().isNotEmpty;
}
