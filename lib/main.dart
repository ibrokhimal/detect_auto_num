import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'screens/plate_scanner_screen.dart';
import 'screens/permission_request_screen.dart';
import 'services/camera_permission_service.dart';

List<CameraDescription> cameras = [];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    cameras = await availableCameras();
  } catch (e) {
    debugPrint('Kamera ro\'yxatini olishda xato: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Raqam aniqlash',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const PermissionGate(),
    );
  }
}

/// Ilovaga kirish darvozasi: avval ruxsatni tekshirib,
/// keyin scanner ekraniga o'tkazadi.
class PermissionGate extends StatefulWidget {
  const PermissionGate({super.key});

  @override
  State<PermissionGate> createState() => _PermissionGateState();
}

class _PermissionGateState extends State<PermissionGate> {
  bool? _granted; // null = tekshirilmoqda

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final state = await CameraPermissionService.check();
    if (!mounted) return;
    setState(() => _granted = state == CameraPermissionState.granted);
  }

  @override
  Widget build(BuildContext context) {
    if (_granted == null) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }
    if (_granted == true) {
      return const PlateScannerScreen();
    }
    return PermissionRequestScreen(
      onGranted: () => setState(() => _granted = true),
    );
  }
}
