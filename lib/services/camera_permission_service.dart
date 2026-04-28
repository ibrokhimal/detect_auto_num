import 'package:permission_handler/permission_handler.dart';

/// Kamera ruxsatini boshqaruvchi service.
enum CameraPermissionState {
  /// Hali so'ralmagan
  notRequested,

  /// Ruxsat berilgan
  granted,

  /// Foydalanuvchi rad etgan (qayta so'rash mumkin)
  denied,

  /// Doimiy rad etilgan — faqat sozlamalardan yoqish mumkin
  permanentlyDenied,

  /// Qurilma cheklovi (masalan, ota-ona nazorati)
  restricted,
}

class CameraPermissionService {
  /// Joriy ruxsat holatini qaytaradi (so'ramaydi).
  static Future<CameraPermissionState> check() async {
    final status = await Permission.camera.status;
    return _mapStatus(status);
  }

  /// Ruxsat so'raydi va natija holatini qaytaradi.
  static Future<CameraPermissionState> request() async {
    final status = await Permission.camera.request();
    return _mapStatus(status);
  }

  /// Telefon sozlamalarini ochadi (permanentlyDenied uchun).
  static Future<bool> openSettings() => openAppSettings();

  static CameraPermissionState _mapStatus(PermissionStatus status) {
    if (status.isGranted || status.isLimited) {
      return CameraPermissionState.granted;
    }
    if (status.isPermanentlyDenied) return CameraPermissionState.permanentlyDenied;
    if (status.isRestricted) return CameraPermissionState.restricted;
    if (status.isDenied) return CameraPermissionState.denied;
    return CameraPermissionState.notRequested;
  }
}
