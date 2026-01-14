import 'package:dio/dio.dart';
import '../../data/dio_helper.dart';

class AuthRepository {
  Future<String> getAccountStatus(int userId, String token) async {
    final response = await DioHelper.getData(
      url: 'users/$userId/status',
      token: 'Bearer $token',
    );

    return response.data['status'];
  }
}
