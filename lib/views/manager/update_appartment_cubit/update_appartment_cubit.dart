import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meta/meta.dart';
import 'package:rent_rest/data/dio_helper.dart';
import '../../landlord_widget_tree.dart';

part 'update_appartment_state.dart';

class UpdateAppartmentCubit extends Cubit<UpdateAppartmentState> {
  UpdateAppartmentCubit() : super(UpdateAppartmentInitial());

  String? token;

  bool? isFurnished;
  int? selectedCityId;

  bool _cityInitialized = false;
  bool _cityChangedByUser = false;

  final ImagePicker picker = ImagePicker();

  Future<void> loadToken() async {
    const storage = FlutterSecureStorage();
    token = await storage.read(key: "Token");
  }

  void setInitialCity(dynamic cityId) {
    if (_cityInitialized || _cityChangedByUser) return;
    final parsed = int.tryParse(cityId?.toString() ?? '');
    if (parsed != null) {
      selectedCityId = parsed;
      _cityInitialized = true;
      emit(UpdateAppartmentCityChangedState());
    }
  }

  void changeFurnished(bool value) {
    isFurnished = value;
    emit(UpdateAppartmentFurnishedChangedState());
  }

  void changeCity(int id) {
    selectedCityId = id;
    _cityChangedByUser = true;
    emit(UpdateAppartmentCityChangedState());
  }

  void updateAppartment({
    required int appartmentID,
    required String description,
    required String price,
  }) async {
    emit(UpdateAppartmentLoadingState());

    await loadToken();

    if (token == null || selectedCityId == null) {
      emit(UpdateAppartmentFailureState(message: 'Unauthenticated'));
      return;
    }

    try {
      await DioHelper.putData(
        url: "apartment/$appartmentID",
        token: 'Bearer ${token!}',
        data: {
          'description': description,
          'price': price,
          'city_id': selectedCityId,
          'is_furnished': isFurnished == true ? 1 : 0,
        },
      );
      emit(UpdateAppartmentSuccessState());
    } catch (e) {
      emit(UpdateAppartmentFailureState(message: e.toString()));
    }
  }

  Future<void> deleteMedia({required int mediaId, required BuildContext context, required int apartmentID}) async {
    emit(DeleteMediaLoadingState(mediaId: mediaId));

    await loadToken();

    if (token == null) {
      emit(DeleteMediaFailureState(mediaId: mediaId, message: 'Unauthenticated'));
      return;
    }

    try {
      await DioHelper.deleteData(
        url: "apartments/$apartmentID/images/$mediaId",
        token: 'Bearer ${token!}',
      );
      emit(DeleteMediaSuccessState(mediaId: mediaId));
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => LandlordWidgetTree()),
            (Route<dynamic> route) => false,
      );
    } catch (e) {
      emit(DeleteMediaFailureState(mediaId: mediaId, message: e.toString()));
    }
  }
}
