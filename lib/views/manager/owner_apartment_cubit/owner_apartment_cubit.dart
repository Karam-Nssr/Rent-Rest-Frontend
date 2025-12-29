import 'package:bloc/bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';
import 'package:rent_rest/data/dio_helper.dart';
import 'package:rent_rest/models/my_apartment_model.dart';

part 'owner_apartment_state.dart';

class OwnerApartmentCubit extends Cubit<OwnerApartmentState> {
  OwnerApartmentCubit() : super(OwnerApartmentInitial());


  List<MyAppartmentModel> myAppartmentModel = [];

  void getApartment() async {
    emit(GetAppartmentLoadingState());

    DioHelper.getData(
      token: 'Bearer 6|ZBynQE7FbnVRnHsZPXa0QOY843rSQpksjliJMZue4b59b492',
      url: 'apartments/myApartments',
    ).then((value) {

      myAppartmentModel = (value.data as List)
          .map((e) => MyAppartmentModel.fromJson(e))
          .toList();

      emit(GetAppartmentSuccessState());
    }).catchError((error) {
      print(error.toString());
      emit(GetAppartmentFailureState());
    });
  }

  void deleteApartment({required int id}) async {
    emit(DeleteAppartmentLoadingState());

    DioHelper.deleteData(
      token: 'Bearer 1|Fu65oRPMbj2DOd7FREomIE9jgJSK2V9ErhLK3gIcbff53b00',
      url: 'apartment/$id',
    ).then((value) {
      emit(DeleteAppartmentSuccessState());
      getApartment();
    }).catchError((error) {
      print(error.toString());
      emit(DeleteAppartmentFailureState());
    });
  }
}
