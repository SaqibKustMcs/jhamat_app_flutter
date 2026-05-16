import 'package:flutter/material.dart';
import 'package:cloth_shop_flutter/utils/controller_toast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../Constants/colors.dart';
import '../../../Controllers/Auth/auth_controller.dart';

class ManageDevicesScreen extends StatefulWidget {
  const ManageDevicesScreen({super.key});

  @override
  State<ManageDevicesScreen> createState() => _ManageDevicesScreenState();
}

class _ManageDevicesScreenState extends State<ManageDevicesScreen> {
  final AuthController authController = Get.find<AuthController>();
  
  List<Map<String, dynamic>> devices = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDevices();
  }

  Future<void> _loadDevices() async {
    setState(() {
      isLoading = true;
    });

    final fetchedDevices = await authController.getUserDevices();
    
    setState(() {
      devices = fetchedDevices;
      isLoading = false;
    });
  }

  IconData _getDeviceIcon(String deviceType) {
    switch (deviceType.toLowerCase()) {
      case 'mobile':
        return Icons.smartphone;
      case 'tablet':
        return Icons.tablet;
      case 'desktop':
        return Icons.computer;
      default:
        return Icons.devices;
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'Unknown';
    
    try {
      final date = DateTime.parse(dateStr);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else {
        return DateFormat('MMM dd, yyyy').format(date);
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  Future<void> _showLogoutDialog(String deviceId, String deviceName, bool isCurrentDevice) async {
    if (isCurrentDevice) {
      controllerToast(
        'Info',
        'You cannot logout from the current device',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
        backgroundColor: background.value,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Logout Device',
          style: TextStyle(
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w700,
            color: darkGrey.value,
          ),
        ),
        content: Text(
          'Are you sure you want to logout from "$deviceName"?',
          style: TextStyle(
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w400,
            color: grey2.value,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: grey2.value,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text(
              'Logout',
              style: TextStyle(
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      );
      },
    );

    if (confirmed == true) {
      final success = await authController.logoutDevice(deviceId);
      if (success) {
        await _loadDevices();
      }
    }
  }

  Future<void> _showLogoutAllDialog() async {
    if (devices.length <= 1) {
      controllerToast(
        'Info',
        'No other devices to logout',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
      return;
    }

    final otherDevicesCount = devices.where((d) => d['isCurrentDevice'] != true).length;

    if (otherDevicesCount == 0) {
      controllerToast(
        'Info',
        'No other devices to logout',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange.shade400,
        colorText: Colors.white,
        margin: const EdgeInsets.all(10),
        duration: const Duration(seconds: 2),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
        backgroundColor: background.value,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Logout All Devices',
          style: TextStyle(
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w700,
            color: darkGrey.value,
          ),
        ),
        content: Text(
          'Are you sure you want to logout from all other devices? ($otherDevicesCount device${otherDevicesCount > 1 ? 's' : ''})',
          style: TextStyle(
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w400,
            color: grey2.value,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: grey2.value,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: const Text(
              'Logout All',
              style: TextStyle(
                fontFamily: "Nunito Sans",
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      );
      },
    );

    if (confirmed == true) {
      final success = await authController.logoutAllDevices();
      if (success) {
        await _loadDevices();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background.value,
      appBar: AppBar(
        backgroundColor: background.value,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: darkGrey.value),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Manage Devices',
          style: TextStyle(
            fontSize: 20,
            fontFamily: "Nunito Sans",
            fontWeight: FontWeight.w700,
            color: darkGrey.value,
          ),
        ),
        actions: [
          if (devices.length > 1)
            IconButton(
              icon: Icon(Icons.logout, color: Colors.red.shade400),
              onPressed: _showLogoutAllDialog,
              tooltip: 'Logout All',
            ),
        ],
      ),
      body: isLoading
          ? Center(
              child: CircularProgressIndicator(color: primaryColor.value),
            )
          : RefreshIndicator(
              onRefresh: _loadDevices,
              color: primaryColor.value,
              child: devices.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.devices_other,
                            size: 80,
                            color: grey2.value,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No devices found',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: "Nunito Sans",
                              fontWeight: FontWeight.w600,
                              color: darkGrey.value,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Pull down to refresh',
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: "Nunito Sans",
                              fontWeight: FontWeight.w400,
                              color: grey2.value,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        // Info Card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: primaryColor.value.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: primaryColor.value.withOpacity(0.25)),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: primaryColor.value,
                                size: 24,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'These are all the devices where you\'re currently logged in. You can logout from any device remotely.',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontFamily: "Nunito Sans",
                                    fontWeight: FontWeight.w400,
                                    color: darkGrey.value,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Devices Count
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            '${devices.length} Active Device${devices.length > 1 ? 's' : ''}',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: "Nunito Sans",
                              fontWeight: FontWeight.w600,
                              color: darkGrey.value,
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        // Device List
                        ...devices.map((device) => _buildDeviceCard(device)).toList(),
                      ],
                    ),
            ),
    );
  }

  Widget _buildDeviceCard(Map<String, dynamic> device) {
    final isCurrentDevice = device['isCurrentDevice'] ?? false;
    final deviceName = device['deviceName'] ?? 'Unknown Device';
    final deviceType = device['deviceType'] ?? 'other';
    final platform = device['platform'] ?? 'Unknown';
    final location = device['location'] ?? 'Unknown location';
    final lastActive = _formatDate(device['lastActive']);
    final deviceId = device['id'];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCurrentDevice
            ? primaryColor.value.withOpacity(0.1)
            : background.value,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrentDevice ? primaryColor.value : lightGrey.value,
          width: isCurrentDevice ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isCurrentDevice
                      ? primaryColor.value.withOpacity(0.2)
                      : lightGrey.value,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _getDeviceIcon(deviceType),
                  color: isCurrentDevice ? primaryColor.value : darkGrey.value,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            deviceName,
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: "Nunito Sans",
                              fontWeight: FontWeight.w600,
                              color: darkGrey.value,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isCurrentDevice) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: primaryColor.value,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'This Device',
                              style: TextStyle(
                                fontSize: 10,
                                fontFamily: "Nunito Sans",
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      platform,
                      style: TextStyle(
                        fontSize: 13,
                        fontFamily: "Nunito Sans",
                        fontWeight: FontWeight.w400,
                        color: grey2.value,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isCurrentDevice)
                IconButton(
                  icon: Icon(
                    Icons.logout,
                    color: Colors.red.shade400,
                  ),
                  onPressed: () => _showLogoutDialog(
                    deviceId,
                    deviceName,
                    isCurrentDevice,
                  ),
                  tooltip: 'Logout',
                ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: lightGrey.value, height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 16, color: grey2.value),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  location,
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: "Nunito Sans",
                    fontWeight: FontWeight.w400,
                    color: grey2.value,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 16),
              Icon(Icons.access_time, size: 16, color: grey2.value),
              const SizedBox(width: 4),
              Text(
                lastActive,
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: "Nunito Sans",
                  fontWeight: FontWeight.w400,
                  color: grey2.value,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

