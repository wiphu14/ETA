import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';
import '../../config/theme_config.dart';
import '../../services/auth_service.dart';
import '../../services/access_log_service.dart';
import '../../services/village_service.dart';
import '../../models/user_model.dart';
import '../../widgets/custom_widgets.dart';

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({Key? key}) : super(key: key);

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  Map<String, dynamic>? currentUser;
  List<AccessLogModel> recentLogs = [];
  List<AccessLogModel> activeLogs = [];
  List<VillageModel> villages = [];
  bool isLoading = true;
  int todayCheckIns = 0;
  int todayCheckOuts = 0;
  int currentInside = 0;
  int selectedVillageIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);
    
    currentUser = await AuthService.getCurrentUser();
    villages = await VillageService.getAllVillages(activeOnly: true);
    
    if (villages.isNotEmpty) {
      // โหลดสถิติวันนี้
      final stats = await AccessLogService.getDailyStats(
        date: DateTime.now(),
        villageId: villages[selectedVillageIndex].id,
      );
      
      if (stats['success']) {
        todayCheckIns = stats['totalEntries'] ?? 0;
        todayCheckOuts = stats['checkedOut'] ?? 0;
        currentInside = stats['stillInside'] ?? 0;
      }
      
      // โหลดคนที่อยู่ภายใน
      activeLogs = await AccessLogService.getActiveAccessLogs(
        villageId: villages[selectedVillageIndex].id,
      );
      
      // โหลดกิจกรรมล่าสุด
      recentLogs = await AccessLogService.getAccessHistory(
        villageId: villages[selectedVillageIndex].id,
        limit: 10,
      );
    }
    
    setState(() => isLoading = false);
  }

  Future<void> _handleLogout() async {
    showDialog(
      context: context,
      builder: (context) => ConfirmationDialog(
        title: 'ออกจากระบบ',
        message: 'คุณต้องการออกจากระบบใช่หรือไม่?',
        confirmText: 'ออกจากระบบ',
        confirmColor: AppTheme.error,
        onConfirm: () async {
          await AuthService.logout();
          if (mounted) {
            Navigator.pushReplacementNamed(context, '/login');
          }
        },
      ),
    );
  }

  void _changeVillage() {
    if (villages.length <= 1) return;
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'เลือกหมู่บ้าน',
                    style: AppTheme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  ...villages.asMap().entries.map((entry) {
                    final index = entry.key;
                    final village = entry.value;
                    final isSelected = index == selectedVillageIndex;
                    
                    return ListTile(
                      leading: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: isSelected 
                              ? AppTheme.primaryGradient 
                              : null,
                          color: isSelected 
                              ? null 
                              : AppTheme.lightBlue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.home_work_rounded,
                          color: isSelected 
                              ? AppTheme.white 
                              : AppTheme.primaryBlue,
                        ),
                      ),
                      title: Text(
                        village.villageName,
                        style: AppTheme.textTheme.titleMedium?.copyWith(
                          fontWeight: isSelected 
                              ? FontWeight.bold 
                              : FontWeight.normal,
                        ),
                      ),
                      subtitle: Text('รหัส: ${village.villageCode}'),
                      trailing: isSelected
                          ? const Icon(
                              Icons.check_circle_rounded,
                              color: AppTheme.primaryBlue,
                            )
                          : null,
                      onTap: () {
                        setState(() {
                          selectedVillageIndex = index;
                        });
                        Navigator.pop(context);
                        _loadData();
                      },
                    );
                  }).toList(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showActiveLogsSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.info.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.people_rounded,
                      color: AppTheme.info,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'อยู่ภายในตอนนี้',
                          style: AppTheme.textTheme.headlineSmall,
                        ),
                        Text(
                          '${activeLogs.length} คน',
                          style: AppTheme.textTheme.bodyMedium?.copyWith(
                            color: AppTheme.info,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: activeLogs.isEmpty
                  ? const Center(
                      child: EmptyStateWidget(
                        title: 'ไม่มีคนอยู่ภายใน',
                        message: 'ไม่มีผู้ที่อยู่ภายในหมู่บ้านในขณะนี้',
                        icon: Icons.people_outline_rounded,
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: activeLogs.length,
                      itemBuilder: (context, index) {
                        final log = activeLogs[index];
                        final checkInTime = DateFormat('HH:mm').format(log.checkInTime);
                        final duration = DateTime.now().difference(log.checkInTime);
                        final hours = duration.inHours;
                        final minutes = duration.inMinutes % 60;

                        return CustomCard(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: log.isResident
                                      ? AppTheme.primaryBlue.withOpacity(0.1)
                                      : AppTheme.warning.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  log.isResident 
                                      ? Icons.person_rounded 
                                      : Icons.person_pin_rounded,
                                  color: log.isResident 
                                      ? AppTheme.primaryBlue 
                                      : AppTheme.warning,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      log.personName ?? 'ไม่ระบุ',
                                      style: AppTheme.textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'เข้า: $checkInTime • อยู่มา: ${hours}ช. ${minutes}น.',
                                      style: AppTheme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: log.isResident
                                      ? AppTheme.primaryBlue.withOpacity(0.1)
                                      : AppTheme.warning.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  log.isResident ? 'ผู้อยู่อาศัย' : 'ผู้มาติดต่อ',
                                  style: AppTheme.textTheme.bodySmall?.copyWith(
                                    color: log.isResident 
                                        ? AppTheme.primaryBlue 
                                        : AppTheme.warning,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text('หน้าหลัก'),
        elevation: 0,
        backgroundColor: AppTheme.white,
        actions: [
          if (villages.length > 1)
            IconButton(
              icon: const Icon(Icons.swap_horiz_rounded),
              onPressed: _changeVillage,
              tooltip: 'เปลี่ยนหมู่บ้าน',
            ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadData,
            tooltip: 'รีเฟรช',
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: _handleLogout,
            tooltip: 'ออกจากระบบ',
          ),
        ],
      ),
      body: isLoading
          ? const LoadingWidget(message: 'กำลังโหลดข้อมูล...')
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(
                  context.responsiveValue(mobile: 16.0, tablet: 24.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome Card with Gradient
                    FadeInDown(
                      duration: const Duration(milliseconds: 400),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 60,
                                  height: 60,
                                  decoration: BoxDecoration(
                                    color: AppTheme.white,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.waving_hand_rounded,
                                    size: 32,
                                    color: AppTheme.warning,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'สวัสดี!',
                                        style: AppTheme.textTheme.bodyMedium?.copyWith(
                                          color: AppTheme.white.withOpacity(0.9),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        currentUser?['full_name'] ?? 'ผู้ใช้',
                                        style: AppTheme.textTheme.headlineSmall?.copyWith(
                                          color: AppTheme.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_rounded,
                                    color: AppTheme.white,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      villages.isNotEmpty 
                                          ? villages[selectedVillageIndex].villageName
                                          : 'ไม่มีหมู่บ้าน',
                                      style: AppTheme.textTheme.bodyMedium?.copyWith(
                                        color: AppTheme.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  if (villages.length > 1)
                                    const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      color: AppTheme.white,
                                      size: 20,
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_rounded,
                                  color: AppTheme.white,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormat('EEEE, d MMMM yyyy', 'th').format(DateTime.now()),
                                  style: AppTheme.textTheme.bodySmall?.copyWith(
                                    color: AppTheme.white.withOpacity(0.9),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Quick Stats
                    Text(
                      'สถิติวันนี้',
                      style: AppTheme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: FadeInLeft(
                            delay: const Duration(milliseconds: 200),
                            duration: const Duration(milliseconds: 400),
                            child: _buildQuickStatCard(
                              title: 'เข้า',
                              value: '$todayCheckIns',
                              icon: Icons.login_rounded,
                              color: AppTheme.success,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FadeInUp(
                            delay: const Duration(milliseconds: 300),
                            duration: const Duration(milliseconds: 400),
                            child: _buildQuickStatCard(
                              title: 'ออก',
                              value: '$todayCheckOuts',
                              icon: Icons.logout_rounded,
                              color: AppTheme.error,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FadeInRight(
                            delay: const Duration(milliseconds: 400),
                            duration: const Duration(milliseconds: 400),
                            child: _buildQuickStatCard(
                              title: 'ภายใน',
                              value: '$currentInside',
                              icon: Icons.people_rounded,
                              color: AppTheme.info,
                              onTap: _showActiveLogsSheet,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Quick Actions
                    Text(
                      'เมนูด่วน',
                      style: AppTheme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: FadeInLeft(
                            delay: const Duration(milliseconds: 500),
                            duration: const Duration(milliseconds: 400),
                            child: _buildQuickActionCard(
                              title: 'บันทึกเข้า-ออก',
                              icon: Icons.qr_code_scanner_rounded,
                              gradient: LinearGradient(
                                colors: [AppTheme.primaryBlue, AppTheme.secondaryBlue],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              onTap: () {
                                Navigator.pushNamed(context, '/check-in-out');
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FadeInRight(
                            delay: const Duration(milliseconds: 600),
                            duration: const Duration(milliseconds: 400),
                            child: _buildQuickActionCard(
                              title: 'ลงทะเบียนผู้มาติดต่อ',
                              icon: Icons.person_add_rounded,
                              gradient: LinearGradient(
                                colors: [AppTheme.warning, Colors.orange],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              onTap: () {
                                Navigator.pushNamed(context, '/visitor-registration');
                              },
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: FadeInLeft(
                            delay: const Duration(milliseconds: 700),
                            duration: const Duration(milliseconds: 400),
                            child: _buildQuickActionCard(
                              title: 'ประวัติการเข้าออก',
                              icon: Icons.history_rounded,
                              gradient: LinearGradient(
                                colors: [AppTheme.info, Colors.blue.shade300],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              onTap: () {
                                Navigator.pushNamed(context, '/access-history');
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FadeInRight(
                            delay: const Duration(milliseconds: 800),
                            duration: const Duration(milliseconds: 400),
                            child: _buildQuickActionCard(
                              title: 'จัดการผู้อยู่อาศัย',
                              icon: Icons.people_alt_rounded,
                              gradient: LinearGradient(
                                colors: [AppTheme.success, Colors.green.shade300],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              onTap: () {
                                Navigator.pushNamed(context, '/resident-management');
                              },
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Recent Activities
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'กิจกรรมล่าสุด',
                          style: AppTheme.textTheme.headlineSmall,
                        ),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.pushNamed(context, '/access-history');
                          },
                          icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                          label: const Text('ดูทั้งหมด'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (recentLogs.isEmpty)
                      const EmptyStateWidget(
                        title: 'ยังไม่มีกิจกรรม',
                        message: 'เริ่มบันทึกการเข้าออกเพื่อดูประวัติ',
                        icon: Icons.history_rounded,
                      )
                    else
                      ...recentLogs.take(5).toList().asMap().entries.map((entry) {
                        final index = entry.key;
                        final log = entry.value;
                        return FadeInUp(
                          delay: Duration(milliseconds: 900 + (index * 100)),
                          duration: const Duration(milliseconds: 400),
                          child: _buildActivityCard(log),
                        );
                      }).toList(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildQuickStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: AppTheme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: AppTheme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionCard({
    required String title,
    required IconData icon,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    return CustomCard(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: gradient.colors.first.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: AppTheme.white,
              size: 32,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: AppTheme.textTheme.titleMedium,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard(AccessLogModel log) {
    final isCheckIn = log.checkOutTime == null;
    final time = DateFormat('HH:mm').format(
      isCheckIn ? log.checkInTime : log.checkOutTime!,
    );
    
    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: (isCheckIn ? AppTheme.success : AppTheme.error).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isCheckIn ? Icons.login_rounded : Icons.logout_rounded,
              color: isCheckIn ? AppTheme.success : AppTheme.error,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log.personName ?? 'ไม่ระบุ',
                  style: AppTheme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: log.isResident 
                            ? AppTheme.primaryBlue.withOpacity(0.1)
                            : AppTheme.warning.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        log.isResident ? 'ผู้อยู่อาศัย' : 'ผู้มาติดต่อ',
                        style: AppTheme.textTheme.bodySmall?.copyWith(
                          color: log.isResident ? AppTheme.primaryBlue : AppTheme.warning,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      time,
                      style: AppTheme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: isCheckIn 
                  ? AppTheme.success.withOpacity(0.1)
                  : AppTheme.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              isCheckIn ? 'เข้า' : 'ออก',
              style: AppTheme.textTheme.bodyMedium?.copyWith(
                color: isCheckIn ? AppTheme.success : AppTheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}