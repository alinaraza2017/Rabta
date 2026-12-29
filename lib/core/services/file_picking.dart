import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/file_types.dart';

typedef PickedFile = ({String name, Uint8List bytes});

/// Lets the user choose files. Null means the user cancelled.
abstract interface class FilePicking {
  Future<PickedFile?> document();
  Future<PickedFile?> csv();
  Future<PickedFile?> screenshot();
}

class DeviceFilePicking implements FilePicking {
  const DeviceFilePicking();

  Future<PickedFile?> _pick(List<String> extensions) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: extensions,
    );
    if (file == null) return null;
    return (name: file.name, bytes: await file.xFile.readAsBytes());
  }

  @override
  Future<PickedFile?> document() => _pick(allowedExtensions);

  @override
  Future<PickedFile?> csv() => _pick(const ['csv']);

  @override
  Future<PickedFile?> screenshot() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 85,
    );
    if (image == null) return null;
    return (name: image.name, bytes: await image.readAsBytes());
  }
}

final filePickingProvider = Provider<FilePicking>(
  (_) => const DeviceFilePicking(),
);
