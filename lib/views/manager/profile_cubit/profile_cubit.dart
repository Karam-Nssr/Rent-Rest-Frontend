import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/dio_helper.dart';
import '../../../models/profile_model.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {

  ProfileCubit() : super(ProfileInitial())
  { loadToken();}

  final ImagePicker picker = ImagePicker();

  Future<void> pickProfileImage(ImageSource source) async {
    final XFile? file = await picker.pickImage(source: source);

    if (file != null) {
      final Uint8List bytes = await file.readAsBytes();
      emit(ProfileImageUpdated(bytes));
    }
  }

  String? token;

  Future<String> loadToken() async {
    final storage = FlutterSecureStorage();
    token = await storage.read(key: "Token");
    return token ?? '';
  }

  ProfileModel? profileModel;

  Future<void> getProfile() async {
    emit(GetProfileLoadingState());

    if (token == null) {
      await loadToken();
    }

    DioHelper.getData(
      url: 'user',
      token: 'Bearer $token',
    ).then((value) {
      profileModel = ProfileModel.fromJson(value.data);
      emit(GetProfileSuccessState());
    }).catchError((error) {
      emit(GetProfileFailureState());
    });
  }


  void removeProfileImage() {
    emit(ProfileImageUpdated(null));
  }
}
