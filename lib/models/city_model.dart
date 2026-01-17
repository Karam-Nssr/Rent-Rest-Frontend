class CityModel {
  int? id;
  String? name;
  int? governorateId;
  String? createdAt;
  String? updatedAt;

  CityModel(
      {this.id, this.name, this.governorateId, this.createdAt, this.updatedAt});

  CityModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    governorateId = json['governorate_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
}
