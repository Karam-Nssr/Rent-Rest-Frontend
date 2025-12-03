import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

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


  void removeProfileImage() {
    emit(ProfileImageUpdated(null));
  }
}
