import 'dart:typed_data';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meta/meta.dart';
import 'package:rent_rest/data/dio_helper.dart';
import 'package:dio/dio.dart';
part 'owner_create_appartment_state.dart';

class OwnerCreateAppartmentCubit extends Cubit<OwnerCreateAppartmentState> {
  OwnerCreateAppartmentCubit() : super(OwnerCreateAppartmentInitial());

  String? token;

  Future<void> loadToken() async {
    final storage = FlutterSecureStorage();
    token = await storage.read(key: "Token");
  }

  final priceController = TextEditingController();
  final descriptionController = TextEditingController();
  final bathNumberController = TextEditingController();
  final bedNumberController = TextEditingController();
  final roomNumberController = TextEditingController();
  final sizeController = TextEditingController();

  final ImagePicker picker = ImagePicker();
  Uint8List? apartmentImage;

  bool isAvailable = true;
  bool isFurnished = true;

  Future<void> pickImage(ImageSource source) async {
    final XFile? image =
    await picker.pickImage(source: source, imageQuality: 80);
    if (image != null) {
      apartmentImage = await image.readAsBytes();
      emit(OwnerCreateAppartmentImageChangedState());
    }
  }

  void removeImage() {
    apartmentImage = null;
    emit(OwnerCreateAppartmentImageChangedState());
  }

  void changeAvailability(bool value) {
    isAvailable = value;
    emit(OwnerCreateAppartmentAvailabilityChangedState());
  }

  void changeFurnished(bool value) {
    isFurnished = value;
    emit(OwnerCreateAppartmentFurnishedChangedState());
  }

  Future<void> createAppartment() async {
    emit(CreateAppartmentLoadingState());

    await loadToken();

    if (token == null) {
      emit(CreateAppartmentFailureState());
      return;
    }

    FormData formData = FormData.fromMap({
      'price': priceController.text,
      'description': descriptionController.text,
      'bathNum': bathNumberController.text,
      'bedNum': bedNumberController.text,
      'roomNum': roomNumberController.text,
      'size': sizeController.text,
      'city_id': 1,
      'is_available': isAvailable ? 1 : 0,
      'is_furnished': isFurnished ? 1 : 0,
      if (apartmentImage != null)
        'image': MultipartFile.fromBytes(
          apartmentImage!,
          filename: 'apartment.jpg',
        ),
      'type': 'villa',
    });

    try {
      await DioHelper.postData(
        url: 'apartment',
        data: formData,
        token: 'Bearer $token',
      );
      emit(CreateAppartmentSuccessState());
    } catch (e) {
      emit(CreateAppartmentFailureState());
    }
  }
}

