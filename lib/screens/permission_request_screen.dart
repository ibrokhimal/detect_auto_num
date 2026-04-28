import 'package:flutter/material.dart';
import '../services/camera_permission_service.dart';

/// Kameraga ruxsat so'rash ekrani.
///
/// Uchta holatni ko'rsatadi:
///   - Boshlang'ich (tushuntirish + "Ruxsat berish" tugmasi)
///   - Rad etilgan (qayta urinish tugmasi)
///   - Doimiy rad etilgan (sozlamalarni ochish tugmasi)
class PermissionRequestScreen extends StatefulWidget {
  /// Ruxsat olingach chaqiriladi
  final VoidCallback onGranted;

  const PermissionRequestScreen({super.key, required this.onGranted});

  @override
  State<PermissionRequestScreen> createState() =>
      _PermissionRequestScreenState();
}

class _PermissionRequestScreenState extends State<PermissionRequestScreen>
    with WidgetsBindingObserver {
  CameraPermissionState _state = CameraPermissionState.notRequested;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkInitial();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Foydalanuvchi sozlamalardan qaytganda holatni qayta tekshirish
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkInitial();
    }
  }

  Future<void> _checkInitial() async {
    final state = await CameraPermissionService.check();
    if (!mounted) return;
    if (state == CameraPermissionState.granted) {
      widget.onGranted();
      return;
    }
    setState(() => _state = state);
  }

  Future<void> _requestPermission() async {
    if (_checking) return;
    setState(() => _checking = true);

    final state = await CameraPermissionService.request();

    if (!mounted) return;
    setState(() {
      _state = state;
      _checking = false;
    });

    if (state == CameraPermissionState.granted) {
      widget.onGranted();
    }
  }

  Future<void> _openSettings() async {
    await CameraPermissionService.openSettings();
    // didChangeAppLifecycleState orqali avtomatik qayta tekshiriladi
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _iconForState(),
                  size: 80,
                  color: _colorForState(),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                _titleForState(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                _messageForState(),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              _buildActionButton(),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconForState() {
    switch (_state) {
      case CameraPermissionState.granted:
        return Icons.check_circle;
      case CameraPermissionState.permanentlyDenied:
        return Icons.settings;
      case CameraPermissionState.restricted:
        return Icons.block;
      default:
        return Icons.camera_alt;
    }
  }

  Color _colorForState() {
    switch (_state) {
      case CameraPermissionState.granted:
        return Colors.greenAccent;
      case CameraPermissionState.permanentlyDenied:
      case CameraPermissionState.restricted:
        return Colors.orangeAccent;
      default:
        return Colors.blueAccent;
    }
  }

  String _titleForState() {
    switch (_state) {
      case CameraPermissionState.notRequested:
        return 'Kameraga ruxsat kerak';
      case CameraPermissionState.denied:
        return 'Ruxsat berilmadi';
      case CameraPermissionState.permanentlyDenied:
        return 'Sozlamalardan yoqing';
      case CameraPermissionState.restricted:
        return 'Kamera cheklangan';
      case CameraPermissionState.granted:
        return 'Tayyor';
    }
  }

  String _messageForState() {
    switch (_state) {
      case CameraPermissionState.notRequested:
        return 'Avtomobil raqamlarini aniqlash uchun ilovaga kameradan foydalanish ruxsatini bering.';
      case CameraPermissionState.denied:
        return 'Ilova kamerasiz ishlay olmaydi. Iltimos, ruxsatni qayta bering.';
      case CameraPermissionState.permanentlyDenied:
        return 'Ruxsatni doimiy rad etgansiz. Telefon sozlamalariga kirib, kameradan foydalanishni yoqing.';
      case CameraPermissionState.restricted:
        return 'Bu qurilmada kameradan foydalanish cheklangan (masalan, ota-ona nazorati orqali).';
      case CameraPermissionState.granted:
        return '';
    }
  }

  Widget _buildActionButton() {
    if (_checking) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    switch (_state) {
      case CameraPermissionState.permanentlyDenied:
        return FilledButton.icon(
          onPressed: _openSettings,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.orangeAccent,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          icon: const Icon(Icons.settings),
          label: const Text(
            'Sozlamalarni ochish',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        );

      case CameraPermissionState.restricted:
        return const SizedBox.shrink();

      default:
        return FilledButton.icon(
          onPressed: _requestPermission,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          icon: const Icon(Icons.camera_alt),
          label: const Text(
            'Ruxsat berish',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        );
    }
  }
}
