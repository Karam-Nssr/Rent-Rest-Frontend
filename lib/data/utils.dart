import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
//import 'package:rentandrest/utils.dart' as _imagePicker;

pickImage(ImageSource source) async{
final ImagePicker imagePicker = ImagePicker();
XFile? file = await imagePicker.pickImage(source: source);

if (file != null){
  return await file.readAsBytes();
}
print('No Images Selected');
return null;
}


