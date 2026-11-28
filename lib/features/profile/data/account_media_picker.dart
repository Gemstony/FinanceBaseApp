import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

class PickedMedia {
  const PickedMedia({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;

  int get sizeInBytes => bytes.lengthInBytes;
}

abstract interface class AccountMediaPicker {
  Future<PickedMedia?> pickPhoto({required bool useCamera});

  Future<PickedMedia?> pickDocument();
}

class DeviceAccountMediaPicker implements AccountMediaPicker {
  DeviceAccountMediaPicker({ImagePicker? imagePicker})
    : _imagePicker = imagePicker ?? ImagePicker();

  final ImagePicker _imagePicker;

  @override
  Future<PickedMedia?> pickPhoto({required bool useCamera}) async {
    final image = await _imagePicker.pickImage(
      source: useCamera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 88,
    );
    if (image == null) return null;
    return PickedMedia(name: image.name, bytes: await image.readAsBytes());
  }

  @override
  Future<PickedMedia?> pickDocument() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'],
    );
    if (files.isEmpty) return null;
    final file = files.first;
    final bytes = await file.readAsBytes();
    return PickedMedia(name: file.name, bytes: bytes);
  }
}

String? validateProfilePhoto(PickedMedia file) {
  const maxBytes = 2 * 1024 * 1024;
  final extension = file.name.split('.').last.toLowerCase();
  if (!const {'jpg', 'jpeg', 'png', 'webp'}.contains(extension)) {
    return 'Choose a JPG, PNG, or WebP image.';
  }
  if (file.sizeInBytes == 0 || file.sizeInBytes > maxBytes) {
    return 'Choose an image no larger than 2 MB.';
  }
  return null;
}

String? validateCustomerDocument(PickedMedia file) {
  const maxBytes = 5 * 1024 * 1024;
  final extension = file.name.split('.').last.toLowerCase();
  if (!const {'pdf', 'jpg', 'jpeg', 'png', 'doc', 'docx'}.contains(extension)) {
    return 'Choose a PDF, JPG, PNG, DOC, or DOCX file.';
  }
  if (file.sizeInBytes == 0 || file.sizeInBytes > maxBytes) {
    return 'Choose a file no larger than 5 MB.';
  }
  return null;
}
