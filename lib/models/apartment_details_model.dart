class ApartmentDetailsModel {
  int? id;
  int? cityId;
  String? city;
  int? userId;
  int? price;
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
  int? starsAvgStars;
  List<Media>? media;
  User? user;
  // List<Null>? comments;

  ApartmentDetailsModel(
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
        this.starsAvgStars,
        this.media,
        this.user,
        // this.comments,
      });

  ApartmentDetailsModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    cityId = json['city_id'];
    city = json['city'];
    userId = json['user_id'];
    price = json['price'];
    description = json['description'];
    roomNum = json['roomNum'];
    bedNum = json['bedNum'];
    bathNum = json['bathNum'];
    size = json['size'];
    isFurnished = json['is_furnished'];
    isAvailable = json['is_available'];
    type = json['type'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    starsAvgStars = json['stars_avg_stars'];
    if (json['media'] != null) {
      media = <Media>[];
      json['media'].forEach((v) {
        media!.add(Media.fromJson(v));
      });
    }
    user = json['user'] != null ? User.fromJson(json['user']) : null;
    // if (json['comments'] != null) {
    //   comments = <Null>[];
    //   json['comments'].forEach((v) {
    //     comments!.add(new Null.fromJson(v));
    //   });
    // }
  }
}

class Media {
  int? id;
  int? apartmentId;
  String? type;
  String? path;
  String? publicId;
  int? isMain;
  String? createdAt;
  String? updatedAt;

  Media(
      {this.id,
        this.apartmentId,
        this.type,
        this.path,
        this.publicId,
        this.isMain,
        this.createdAt,
        this.updatedAt});

  Media.fromJson(Map<String, dynamic> json) {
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

class User {
  int? id;

  User({this.id});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
  }
}
