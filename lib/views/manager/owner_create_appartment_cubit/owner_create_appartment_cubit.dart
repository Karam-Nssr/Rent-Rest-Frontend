// import 'dart:core';
import 'dart:core';
import 'dart:typed_data';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meta/meta.dart';
import 'package:rent_rest/data/dio_helper.dart';
import 'package:dio/dio.dart';
import '../../landlord_widget_tree.dart';
part 'owner_create_appartment_state.dart';

class OwnerCreateAppartmentCubit extends Cubit<OwnerCreateAppartmentState> {
  OwnerCreateAppartmentCubit() : super(OwnerCreateAppartmentInitial());

  String? token;

  Future<void> loadToken() async {
    const storage = FlutterSecureStorage();
    token = await storage.read(key: "Token");
  }

  final priceController = TextEditingController();
  final descriptionController = TextEditingController();
  final bathNumberController = TextEditingController();
  final bedNumberController = TextEditingController();
  final roomNumberController = TextEditingController();
  final sizeController = TextEditingController();

  final ImagePicker picker = ImagePicker();
  final List<Uint8List> apartmentImages = [];

  bool isAvailable = true;
  bool isFurnished = true;

  final List<String> typeOptions = const ['villa', 'suite', 'apartment'];
  String selectedType = 'villa';

  int? selectedCityId = 1;

  void changeCity(int value) {
    selectedCityId = value;
    emit(OwnerCreateAppartmentCityChangedState());
  }

  void changeType(String value) {
    selectedType = value;
    emit(OwnerCreateAppartmentTypeChangedState());
  }

  Future<void> pickImages(ImageSource source) async {
    if (source == ImageSource.gallery) {
      final List<XFile> images = await picker.pickMultiImage(imageQuality: 80);
      if (images.isEmpty) return;

      for (final img in images) {
        apartmentImages.add(await img.readAsBytes());
      }
      emit(OwnerCreateAppartmentImageChangedState());
      return;
    }

    final XFile? image = await picker.pickImage(source: source, imageQuality: 80);
    if (image != null) {
      apartmentImages.add(await image.readAsBytes());
      emit(OwnerCreateAppartmentImageChangedState());
    }
  }

  void removeImageAt(int index) {
    if (index < 0 || index >= apartmentImages.length) return;
    apartmentImages.removeAt(index);
    emit(OwnerCreateAppartmentImageChangedState());
  }

  void clearImages() {
    apartmentImages.clear();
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

  String? _validate() {
    final desc = descriptionController.text.trim();
    final priceText = priceController.text.trim();
    final sizeText = sizeController.text.trim();
    final roomText = roomNumberController.text.trim();
    final bedText = bedNumberController.text.trim();
    final bathText = bathNumberController.text.trim();

    if (desc.isEmpty) return 'Description is required';

    if (priceText.isEmpty) return 'Monthly price is required';
    final price = double.tryParse(priceText);
    if (price == null || price <= 0) return 'Monthly price must be a valid number';

    if (sizeText.isEmpty) return 'Area is required';
    final size = double.tryParse(sizeText);
    if (size == null || size <= 0) return 'Area must be a valid number';

    if (roomText.isEmpty) return 'Rooms count is required';
    final rooms = int.tryParse(roomText);
    if (rooms == null || rooms <= 0) return 'Rooms count must be a valid number';

    if (bedText.isEmpty) return 'Beds count is required';
    final beds = int.tryParse(bedText);
    if (beds == null || beds <= 0) return 'Beds count must be a valid number';

    if (bathText.isEmpty) return 'Bathrooms count is required';
    final baths = int.tryParse(bathText);
    if (baths == null || baths <= 0) return 'Bathrooms count must be a valid number';

    if (selectedType.trim().isEmpty) return 'Type is required';
    if (!typeOptions.contains(selectedType)) return 'Invalid type';

    if (selectedCityId == null) return 'City is required';

    if (apartmentImages.isEmpty) return 'Please add at least one image';

    return null;
  }

  Future<void> createAppartment({required BuildContext context}) async {
    emit(CreateAppartmentLoadingState());

    await loadToken();

    if (token == null) {
      emit(CreateAppartmentFailureState(message: 'Missing token'));
      return;
    }

    final validationError = _validate();
    if (validationError != null) {
      emit(OwnerCreateAppartmentValidationErrorState(validationError));
      return;
    }

    final Map<String, dynamic> data = {
      'price': priceController.text.trim(),
      'description': descriptionController.text.trim(),
      'bathNum': bathNumberController.text.trim(),
      'bedNum': bedNumberController.text.trim(),
      'roomNum': roomNumberController.text.trim(),
      'size': sizeController.text.trim(),
      'city_id': selectedCityId,
      'is_available': isAvailable ? 1 : 0,
      'is_furnished': isFurnished ? 1 : 0,
      'type': selectedType,
    };

    for (int i = 0; i < apartmentImages.length; i++) {
      data['file[$i]'] = MultipartFile.fromBytes(
        apartmentImages[i],
        filename: 'apartment_$i.jpg',
      );
    }

    final formData = FormData.fromMap(data);

    try {
      await DioHelper.postData(
        url: 'apartment',
        data: formData,
        token: 'Bearer $token',
      );
      emit(CreateAppartmentSuccessState());
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => LandlordWidgetTree()),
            (route) => false,
      );
    } catch (e) {
      emit(CreateAppartmentFailureState(message: 'Request failed'));
    }
  }

  @override
  Future<void> close() {
    priceController.dispose();
    descriptionController.dispose();
    bathNumberController.dispose();
    bedNumberController.dispose();
    roomNumberController.dispose();
    sizeController.dispose();
    return super.close();
  }
}
