import '../../models/profile_model.dart';
import '../../data/dio_helper.dart';

class ProfileRepository {
  Future<ProfileModel> getProfile(String token) async {
    final response = await DioHelper.getData(
      url: 'user',
      token: 'Bearer $token',
    );

    return ProfileModel.fromJson(response.data);
  }
}
