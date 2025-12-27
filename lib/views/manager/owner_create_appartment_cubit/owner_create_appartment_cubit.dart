import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:meta/meta.dart';
import 'package:rent_rest/data/dio_helper.dart';

part 'owner_create_appartment_state.dart';

class OwnerCreateAppartmentCubit extends Cubit<OwnerCreateAppartmentState> {
  OwnerCreateAppartmentCubit() : super(OwnerCreateAppartmentInitial());

  final priceController = TextEditingController();
  final descriptionController = TextEditingController();
  final bathNumberController = TextEditingController();
  final bedNumberController = TextEditingController();
  final roomNumberController = TextEditingController();
  final sizeController = TextEditingController();

  bool isAvailable = true;
  bool isFurnished = true;

  void createAppartment(){
    emit(CreateAppartmentLoadingState());

    DioHelper.postData(
      url: 'apartment',
      token: '',
      data: {
        'price' : priceController.text,
        'description' : descriptionController.text,
        'bathNumber': bathNumberController.text,
        'bedNumber': bathNumberController.text,
        'roomNumber': roomNumberController.text,
        'size': sizeController.text,

        'city_id' : 1,
        'is_available' : isAvailable,

      },
    ).then((value) {
      print(value);
      emit(CreateAppartmentSuccessState());
    }).catchError((error) {
      print(error.toString());
      emit(CreateAppartmentFailureState());
    });
  }
}
