class ProfileModel {
  int? id;
  String? firstName;
  String? lastName;
  String? phone;
  String? email;
  String? birthDate;
  String? role;
  String? emailVerifiedAt;
  String? createdAt;
  String? updatedAt;
  String? id_image_public_id;
  String? id_image_url;
  String? personal_image_public_id;
  String? personal_image_url;
  String? status;

  ProfileModel(
      {this.id,
        this.firstName,
        this.lastName,
        this.phone,
        this.email,
        this.birthDate,
        this.role,
        this.emailVerifiedAt,
        this.createdAt,
        this.updatedAt,
        this.id_image_public_id,
        this.id_image_url,
        this.personal_image_public_id,
        this.personal_image_url,
        this.status,
      });


  ProfileModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    phone = json['phone'];
    email = json['email'];
    birthDate = json['BirthDate'];
    role = json['role'];
    emailVerifiedAt = json['email_verified_at'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    personal_image_public_id= json['personal_image_public_id'];
    personal_image_url= json['personal_image_url'];
    id_image_public_id=json ['id_image_public_id'];
    id_image_url=json ['id_image_url'];
    status=json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['first_name'] = this.firstName;
    data['last_name'] = this.lastName;
    data['phone'] = this.phone;
    data['email'] = this.email;
    data['BirthDate'] = this.birthDate;
    data['role'] = this.role;
    data['email_verified_at'] = this.emailVerifiedAt;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    data['status']=this.status;
    return data;
  }
}
