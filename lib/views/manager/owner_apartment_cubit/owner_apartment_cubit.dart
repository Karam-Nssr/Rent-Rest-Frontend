import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:meta/meta.dart';
import 'package:rent_rest/data/dio_helper.dart';
import 'package:rent_rest/models/my_apartment_model.dart';

part 'owner_apartment_state.dart';

class OwnerApartmentCubit extends Cubit<OwnerApartmentState> {
  OwnerApartmentCubit() : super(OwnerApartmentInitial());

  String? token;
  List<MyAppartmentModel> myAppartmentModel = [];

  Future<void> loadToken() async {
    final storage = FlutterSecureStorage();
    token = await storage.read(key: "Token");
  }

  Future<void> getApartment() async {
    emit(GetAppartmentLoadingState());

    await loadToken();

    if (token == null) {
      emit(GetAppartmentFailureState());
      return;
    }

    try {
      final value = await DioHelper.getData(
        url: 'apartments/myApartments',
        token: 'Bearer $token',
      );

      myAppartmentModel = (value.data as List)
          .map((e) => MyAppartmentModel.fromJson(e))
          .toList();

      emit(GetAppartmentSuccessState());
    } catch (e) {
      emit(GetAppartmentFailureState());
    }
  }

  Future<void> deleteApartment({required int id}) async {
    emit(DeleteAppartmentLoadingState());

    await loadToken();

    if (token == null) {
      emit(DeleteAppartmentFailureState());
      return;
    }

    try {
      await DioHelper.deleteData(
        url: 'apartment/$id',
        token: 'Bearer $token',
      );
      emit(DeleteAppartmentSuccessState());
      getApartment();
    } catch (e) {
      emit(DeleteAppartmentFailureState());
    }
  }
}

