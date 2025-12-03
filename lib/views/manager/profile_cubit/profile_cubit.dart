import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../data/dio_helper.dart';
import '../../../models/profile_model.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileInitial());

  final ImagePicker picker = ImagePicker();

  Future<void> pickProfileImage(ImageSource source) async {
    final XFile? file = await picker.pickImage(source: source);

    if (file != null) {
      final Uint8List bytes = await file.readAsBytes();
      emit(ProfileImageUpdated(bytes));
    }
  }

  ProfileModel? profileModel;

  void getProfile() {
    emit(GetProfileLoadingState());

    DioHelper.getData(
      url: 'user/profile',
      token: '1|8PSqNqYPBbdH1wPqYqFbPwq8NaUB51dSFdgMkkaY09586da8',
    ).then((value) {
      profileModel = ProfileModel.fromJson(value.data);
      emit(GetProfileSuccessState());
    }).catchError((error) {
      print("Profile error: $error");
      emit(GetProfileFailureState());
    });
  }

  void removeProfileImage() {
    emit(ProfileImageUpdated(null));
  }
}
