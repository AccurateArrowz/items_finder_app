import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

enum PermissionStatusResult { granted, denied, permanentlyDenied }

class MediaPickerService {
  final ImagePicker _picker = ImagePicker();
  static const int imageQuality = 80;

  Future<PermissionStatusResult> requestMediaPermissions() async {
    final Permission camera = Permission.camera;
    final Permission storage = Platform.isIOS ? Permission.photos : Permission.storage;

    final bool cameraGranted = (await camera.status).isGranted || (await camera.request()).isGranted;
    final bool storageGranted = (await storage.status).isGranted || (await storage.request()).isGranted;

    final bool cameraPermanent = (await camera.status).isPermanentlyDenied;
    final bool storagePermanent = (await storage.status).isPermanentlyDenied;

    if (cameraGranted && storageGranted) {
      return PermissionStatusResult.granted;
    }

    if (cameraPermanent || storagePermanent) {
      return PermissionStatusResult.permanentlyDenied;
    }

    return PermissionStatusResult.denied;
  }

  Future<List<XFile>> pickMultiImages() async {
    return await _picker.pickMultiImage(imageQuality: imageQuality);
  }
}
