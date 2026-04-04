import 'package:cloth_shop_flutter/Services/platform_maintenance_service.dart';
import 'package:cloth_shop_flutter/View/Screens/SplashScreen/splashScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Full-screen block when [PlatformMaintenanceService] reports maintenance on.
class MaintenanceScreen extends StatefulWidget {
  final String message;

  const MaintenanceScreen({super.key, required this.message});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  late String _message;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _message = widget.message;
  }

  Future<void> _retry() async {
    setState(() => _checking = true);
    final status = await PlatformMaintenanceService.fetch();
    if (!mounted) return;
    setState(() => _checking = false);
    if (!status.enabled) {
      Get.offAll(() => const SplashScreen(), transition: Transition.fadeIn);
    } else {
      setState(() => _message = status.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.build_circle_outlined,
                size: 72,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 24),
              Text(
                'Under maintenance',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade100,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey.shade400,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 36),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _checking ? null : _retry,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xffe82643),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: _checking
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Check again'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
