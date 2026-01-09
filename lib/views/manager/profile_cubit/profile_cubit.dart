import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/dio_helper.dart';
import '../../../models/profile_model.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(ProfileInitial()) {
    loadToken();
  }

  Map<String, Color> colors = {
    'pending': Colors.orange,
    'active': Colors.green,
    'inactive': Colors.red,
  };

  final ImagePicker picker = ImagePicker();

  XFile? profileFile;
  Uint8List? profileImage;

  Future<void> pickProfileImage(ImageSource source) async {
    final XFile? file = await picker.pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 1280,
      maxHeight: 1280,
    );

    if (file != null) {
      profileFile = file;
      profileImage = await file.readAsBytes();
      emit(ProfileImageUpdated(profileImage));
    }
  }

  String? token;

  Future<String> loadToken() async {
    const storage = FlutterSecureStorage();
    token = await storage.read(key: "Token");
    return token ?? '';
  }

  void changeImage() async {
    if (profileFile == null) return;

    emit(ChangeImageLoadingState());

    if (token == null) {
      await loadToken();
    }

    final formData = FormData.fromMap({
      '_method': 'PUT',
      'personal_image': await MultipartFile.fromFile(
        profileFile!.path,
        filename: profileFile!.name,
      ),
    });

    DioHelper.postData(
      url: 'user/editImage',
      token: 'Bearer $token',
      data: formData,
    ).then((value) {
      getProfile();
      emit(ChangeImageSuccessState());
    }).catchError((error) {
      String msg = 'Failed';
      if (error is DioException) {
        final data = error.response?.data;
        if (data is Map && data['message'] != null) {
          msg = data['message'].toString();
        }
      }
      emit(ChangeImageFailureState(msg));
    });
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
    profileFile = null;
    profileImage = null;
    emit(ProfileImageUpdated(null));
  }
}
