import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:meta/meta.dart';
import 'package:rent_rest/data/dio_helper.dart';
import 'package:rent_rest/models/city_model.dart';
import 'package:rent_rest/models/my_apartment_model.dart';

part 'owner_apartment_state.dart';

class OwnerApartmentCubit extends Cubit<OwnerApartmentState> {
  OwnerApartmentCubit() : super(OwnerApartmentInitial());

  static OwnerApartmentCubit get(context) => BlocProvider.of(context);

  String? token;
  List<MyAppartmentModel> myAppartmentModel = [];
  List<CityModel> citiesModel = [];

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
      print(e.toString());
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

  Future<void> getCities() async {
    emit(GetCitiesLoadingState());

    await loadToken();

    if (token == null) {
      emit(GetCitiesFailureState());
      return;
    }

    try {
      final value = await DioHelper.getData(
        url: 'cities',
        token: 'Bearer $token',
      );

      citiesModel = (value.data as List)
          .map((e) => CityModel.fromJson(e))
          .toList();

      emit(GetCitiesSuccessState());
    } catch (e) {
      print(e.toString());
      emit(GetCitiesFailureState());
    }
  }
}