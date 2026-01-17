class MyAppartmentModel {
  int? id;
  int? cityId;
  String? city;
  int? userId;
  String? price;
  String? description;
  int? roomNum;
  int? bedNum;
  int? bathNum;
  int? size;
  int? isFurnished;
  int? isAvailable;
  String? type;
  String? createdAt;
  String? updatedAt;
  MainImage? mainImage;
  String? ownerNumber;

  MyAppartmentModel(
      {this.id,
        this.cityId,
        this.city,
        this.userId,
        this.price,
        this.description,
        this.roomNum,
        this.bedNum,
        this.bathNum,
        this.size,
        this.isFurnished,
        this.isAvailable,
        this.type,
        this.createdAt,
        this.updatedAt,
        this.ownerNumber,
        this.mainImage});

  MyAppartmentModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    cityId = json['city_id'];
    city = json['city'];
    userId = json['user_id'];
    price = json['price'].toString();
    description = json['description'];
    roomNum = json['roomNum'];
    bedNum = json['bedNum'];
    bathNum = json['bathNum'];
    size = json['size'];
    isFurnished = json['is_furnished'];
    isAvailable = json['is_available'];
    type = json['type'];
    ownerNumber = json['ownerNumber'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    mainImage = json['main_image'] != null
        ? MainImage.fromJson(json['main_image'])
        : null;
  }
}

class MainImage {
  int? id;
  int? apartmentId;
  String? type;
  String? path;
  String? publicId;
  int? isMain;
  String? createdAt;
  String? updatedAt;

  MainImage(
      {this.id,
        this.apartmentId,
        this.type,
        this.path,
        this.publicId,
        this.isMain,
        this.createdAt,
        this.updatedAt});

  MainImage.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    apartmentId = json['apartment_id'];
    type = json['type'];
    path = json['path'];
    publicId = json['public_id'];
    isMain = json['is_main'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }
}
