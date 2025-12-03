class ProfileModel {
  int? id;
  String? name;
  String? phone;
  String? email;
  String? birthDate;
  String? role;
  String? emailVerifiedAt;
  String? createdAt;
  String? updatedAt;

  ProfileModel({
    this.id,
    this.name,
    this.phone,
    this.email,
    this.birthDate,
    this.role,
    this.emailVerifiedAt,
    this.createdAt,
    this.updatedAt,
  });

  ProfileModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    phone = json['phone'];
    email = json['email'];
    birthDate = json['BirthDate'];
    role = json['role'];
    emailVerifiedAt = json['email_verified_at'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'BirthDate': birthDate,
      'role': role,
      'email_verified_at': emailVerifiedAt,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
