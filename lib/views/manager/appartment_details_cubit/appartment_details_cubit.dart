import 'package:bloc/bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:meta/meta.dart';
import 'package:rent_rest/data/dio_helper.dart';
import 'package:rent_rest/models/apartment_details_model.dart';

part 'appartment_details_state.dart';

class AppartmentDetailsCubit extends Cubit<AppartmentDetailsState> {
  AppartmentDetailsCubit() : super(AppartmentDetailsInitial());

  String? token;
  ApartmentDetailsModel? details;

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
}
