import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../Controllers/Auth/auth_controller.dart';
import '../../../Controllers/theme_controller.dart';
import '../../../Constants/colors.dart';

class LoginHistoryScreen extends StatefulWidget {
  const LoginHistoryScreen({super.key});

  @override
  State<LoginHistoryScreen> createState() => _LoginHistoryScreenState();
}

class _LoginHistoryScreenState extends State<LoginHistoryScreen> {
  final AuthController _authController = Get.find<AuthController>();
  final ThemeController _themeController = Get.find<ThemeController>();
  
  List<Map<String, dynamic>> _loginHistory = [];
  Map<String, dynamic>? _statistics;
  bool _isLoading = true;
  String? _filterStatus;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    final history = await _authController.getLoginHistory(
      limit: 50,
      status: _filterStatus,
    );
    final stats = await _authController.getLoginStatistics();
    
    setState(() {
      _loginHistory = history;
      _statistics = stats;
      _isLoading = false;
    });
  }

  void _onFilterChanged(String? status) {
    setState(() {
      _filterStatus = status;
    });
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
      backgroundColor: background.value,
      appBar: AppBar(
        backgroundColor: background.value,
        elevation: 0.5,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: darkGrey.value),
          onPressed: () => Get.back(),
        ),
        title: Text(
          'Login History',
          style: TextStyle(
            color: darkGrey.value,
            fontSize: 18,
            fontWeight: FontWeight.w600,
            fontFamily: 'Nunito Sans',
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: darkGrey.value),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: primaryColor.value))
          : RefreshIndicator(
              onRefresh: _loadData,
              color: primaryColor.value,
              child: CustomScrollView(
                slivers: [
                  // Statistics Card
                  if (_statistics != null)
                    SliverToBoxAdapter(
                      child: _buildStatisticsCard(),
                    ),
                  
                  // Filter Chips
                  SliverToBoxAdapter(
                    child: _buildFilterChips(),
                  ),
                  
                  // Login History List
                  _loginHistory.isEmpty
                      ? SliverFillRemaining(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.history,
                                  size: 80,
                                  color: grey2.value,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No login history found',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: grey2.value,
                                    fontFamily: 'Nunito Sans',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return _buildLoginHistoryItem(_loginHistory[index]);
                            },
                            childCount: _loginHistory.length,
                          ),
                        ),
                ],
              ),
            ),
    ));
  }

  Widget _buildStatisticsCard() {
    final stats = _statistics!;
    
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryColor.value, primaryColor.value.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: primaryColor.value.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.analytics_outlined, color: Colors.white, size: 24),
              SizedBox(width: 8),
              Text(
                'Statistics',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem(
                'Total',
                stats['totalLogins'].toString(),
                Icons.login,
              ),
              _buildStatItem(
                'Success',
                stats['successfulLogins'].toString(),
                Icons.check_circle_outline,
              ),
              _buildStatItem(
                'Failed',
                stats['failedLogins'].toString(),
                Icons.error_outline,
              ),
              _buildStatItem(
                'Devices',
                stats['uniqueDevices'].toString(),
                Icons.devices,
              ),
            ],
          ),
          if (stats['lastLogin'] != null) ...[
            const SizedBox(height: 16),
            const Divider(color: Colors.white30),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.access_time, color: Colors.white70, size: 16),
                const SizedBox(width: 8),
                Text(
                  'Last login: ${_formatDateTime(stats['lastLogin'])}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _buildFilterChip('All', null),
            const SizedBox(width: 8),
            _buildFilterChip('Success', 'success'),
            const SizedBox(width: 8),
            _buildFilterChip('Failed', 'failed'),
            const SizedBox(width: 8),
            _buildFilterChip('Blocked', 'blocked'),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String? status) {
    final isSelected = _filterStatus == status;
    
    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          fontFamily: 'Nunito Sans',
        ),
      ),
      selected: isSelected,
      onSelected: (selected) {
        _onFilterChanged(selected ? status : null);
      },
      backgroundColor: cardColor.value,
      selectedColor: primaryColor.value.withOpacity(0.2),
      checkmarkColor: primaryColor.value,
      labelStyle: TextStyle(
        color: isSelected ? primaryColor.value : grey2.value,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        fontFamily: 'Nunito Sans',
      ),
    );
  }

  Widget _buildLoginHistoryItem(Map<String, dynamic> item) {
    final status = item['status'] as String;
    final isSuccess = status == 'success';
    final isFailed = status == 'failed';
    
    Color statusColor = isSuccess 
        ? greenCardColor.value 
        : isFailed 
            ? redCardColor.value 
            : yellowColor.value;
    
    IconData statusIcon = isSuccess
        ? Icons.check_circle
        : isFailed
            ? Icons.cancel
            : Icons.block;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: cardColor.value,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor.value),
        boxShadow: appShadow.value,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(statusIcon, color: statusColor, size: 24),
          ),
          title: Text(
            item['deviceName'] ?? 'Unknown Device',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: darkGrey.value,
              fontFamily: 'Nunito Sans',
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                _formatDateTime(item['loginAt']),
                style: TextStyle(
                  fontSize: 13,
                  color: grey2.value,
                  fontFamily: 'Nunito Sans',
                ),
              ),
              if (isFailed && item['failureReason'] != null) ...[
                const SizedBox(height: 4),
                Text(
                  item['failureReason'],
                  style: TextStyle(
                    fontSize: 12,
                    color: redCardColor.value,
                    fontStyle: FontStyle.italic,
                    fontFamily: 'Nunito Sans',
                  ),
                ),
              ],
            ],
          ),
          trailing: _buildLoginMethodBadge(item['loginMethod'] ?? 'password'),
          children: [
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  _buildDetailRow(Icons.phone_android, 'Device Type', 
                      _capitalizeFirst(item['deviceType'] ?? 'Unknown')),
                  _buildDetailRow(Icons.computer, 'Platform', 
                      item['platform'] ?? 'Unknown'),
                  _buildDetailRow(Icons.web, 'Browser', 
                      item['browser'] ?? 'Unknown'),
                  _buildDetailRow(Icons.location_on, 'IP Address', 
                      item['ipAddress'] ?? 'Unknown'),
                  if (item['location'] != null)
                    _buildDetailRow(Icons.place, 'Location', 
                        item['location']),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoginMethodBadge(String method) {
    IconData icon;
    Color color;
    
    switch (method.toLowerCase()) {
      case '2fa':
        icon = Icons.security;
        color = primaryColor.value;
        break;
      case 'biometric':
        icon = Icons.fingerprint;
        color = primaryColorDull.value;
        break;
      default:
        icon = Icons.password;
        color = grey2.value;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            method.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: grey2.value),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: grey2.value,
                fontFamily: 'Nunito Sans',
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: darkGrey.value,
                fontFamily: 'Nunito Sans',
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(dynamic dateTime) {
    try {
      DateTime dt;
      if (dateTime is String) {
        dt = DateTime.parse(dateTime);
      } else if (dateTime is DateTime) {
        dt = dateTime;
      } else {
        return 'Unknown';
      }
      
      final now = DateTime.now();
      final difference = now.difference(dt);
      
      if (difference.inMinutes < 1) {
        return 'Just now';
      } else if (difference.inHours < 1) {
        return '${difference.inMinutes}m ago';
      } else if (difference.inHours < 24) {
        return '${difference.inHours}h ago';
      } else if (difference.inDays < 7) {
        return '${difference.inDays}d ago';
      } else {
        return DateFormat('MMM dd, yyyy • HH:mm').format(dt);
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}

