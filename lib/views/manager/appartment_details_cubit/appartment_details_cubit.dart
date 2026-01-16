import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meta/meta.dart';
import 'package:rent_rest/data/dio_helper.dart';
import 'package:rent_rest/models/apartment_details_model.dart';
import 'package:rent_rest/views/landlord_widget_tree.dart';

part 'appartment_details_state.dart';

class AppartmentDetailsCubit extends Cubit<AppartmentDetailsState> {
  AppartmentDetailsCubit() : super(AppartmentDetailsInitial());

  String? token;
  ApartmentDetailsModel? details;

  final ImagePicker picker = ImagePicker();

  Uint8List? apartmentImage;

  Future<void> pickImage(ImageSource source) async {
    if (source == ImageSource.gallery) {
      final XFile? image =
      await picker.pickImage(source: source, imageQuality: 80);

      if (image == null) return;

      apartmentImage = await image.readAsBytes();
      emit(AddAppartmentImageChangedState());
    }
  }

  Future<void> loadToken() async {
    const storage = FlutterSecureStorage();
    token = await storage.read(key: "Token");
  }

  Future<void> getApartmentDetails({required int id}) async {
    emit(AppartmentDetailsLoadingState());

    await loadToken();

    if (token == null) {
      emit(AppartmentDetailsFailureState(message: 'Unauthenticated'));
      return;
    }

    try {
      final value = await DioHelper.getData(
        url: 'apartment/$id',
        token: 'Bearer $token',
      );

      details = ApartmentDetailsModel.fromJson(value.data);
      emit(AppartmentDetailsSuccessState(details: details!));
    } catch (e) {
      emit(AppartmentDetailsFailureState(message: e.toString()));
    }
  }

  void reset() {
    details = null;
    emit(AppartmentDetailsInitial());
  }

  Future<void> addApartmentImage({required BuildContext context}) async {
    emit(AddAppartmentLoadingState());

    await loadToken();

    if (token == null) {
      emit(AddAppartmentFailureState(message: 'Missing token'));
      return;
    }

    final Map<String, dynamic> data = {};

    if (apartmentImage == null) {
      emit(AddAppartmentFailureState(message: 'No image selected'));
      return;
    }

    data['file'] = MultipartFile.fromBytes(
      apartmentImage!,
      filename: 'apartment.jpg',
    );

    final formData = FormData.fromMap(data);

    try {
      await DioHelper.postData(
        url: 'apartments/${details?.id}/images',
        data: formData,
        token: 'Bearer $token',
      );
      emit(AddAppartmentSuccessState());
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => LandlordWidgetTree()),
            (route) => false,
      );
    } catch (e) {
      emit(AddAppartmentFailureState(message: 'Request failed'));
    }
  }
}
