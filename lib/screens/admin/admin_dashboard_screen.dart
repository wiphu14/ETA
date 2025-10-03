import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../config/theme_config.dart';
import '../../services/auth_service.dart';
import '../../widgets/custom_widgets.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, dynamic>? currentUser;
  Map<String, int> stats = {
    'totalVillages': 0,
    'totalResidents': 0,
    'totalUsers': 0,
    'todayEntries': 0,
  };
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => isLoading = true);
    
    currentUser = await AuthService.getCurrentUser();
    
    // TODO: โหลดสถิติจากฐานข้อมูล
    // ตัวอย่างข้อมูล
    await Future.delayed(const Duration(seconds: 1));
    stats = {
      'totalVillages': 12,
      'totalResidents': 456,
      'totalUsers': 8,
      'todayEntries': 89,
    };
    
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text('แดชบอร์ดผู้ดูแล'),
        elevation: 0,
        backgroundColor: AppTheme.white,
        actions: [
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
                    // Welcome Card
                    FadeInDown(
                      duration: const Duration(milliseconds: 400),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: AppTheme.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.admin_panel_settings_rounded,
                                size: 32,
                                color: AppTheme.primaryBlue,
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
                                    currentUser?['full_name'] ?? 'ผู้ดูแล',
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
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Statistics Cards
                    Text(
                      'สถิติภาพรวม',
                      style: AppTheme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),

                    // Row 1
                    Row(
                      children: [
                        Expanded(
                          child: FadeInLeft(
                            delay: const Duration(milliseconds: 200),
                            duration: const Duration(milliseconds: 400),
                            child: StatCard(
                              title: 'หมู่บ้านทั้งหมด',
                              value: '${stats['totalVillages']}',
                              icon: Icons.location_city_rounded,
                              color: AppTheme.primaryBlue,
                              onTap: () {
                                Navigator.pushNamed(context, '/village-management');
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FadeInRight(
                            delay: const Duration(milliseconds: 200),
                            duration: const Duration(milliseconds: 400),
                            child: StatCard(
                              title: 'ผู้อยู่อาศัย',
                              value: '${stats['totalResidents']}',
                              icon: Icons.people_rounded,
                              color: AppTheme.success,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Row 2
                    Row(
                      children: [
                        Expanded(
                          child: FadeInLeft(
                            delay: const Duration(milliseconds: 400),
                            duration: const Duration(milliseconds: 400),
                            child: StatCard(
                              title: 'ผู้ใช้งาน',
                              value: '${stats['totalUsers']}',
                              icon: Icons.supervised_user_circle_rounded,
                              color: AppTheme.warning,
                              onTap: () {
                                Navigator.pushNamed(context, '/user-management');
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FadeInRight(
                            delay: const Duration(milliseconds: 400),
                            duration: const Duration(milliseconds: 400),
                            child: StatCard(
                              title: 'เข้าวันนี้',
                              value: '${stats['todayEntries']}',
                              icon: Icons.login_rounded,
                              color: AppTheme.info,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Menu Cards
                    Text(
                      'เมนูจัดการ',
                      style: AppTheme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 16),

                    FadeInUp(
                      delay: const Duration(milliseconds: 600),
                      duration: const Duration(milliseconds: 400),
                      child: _buildMenuCard(
                        icon: Icons.home_work_rounded,
                        title: 'จัดการหมู่บ้าน',
                        subtitle: 'เพิ่ม แก้ไข ลบข้อมูลหมู่บ้าน',
                        color: AppTheme.primaryBlue,
                        onTap: () {
                          Navigator.pushNamed(context, '/village-management');
                        },
                      ),
                    ),

                    FadeInUp(
                      delay: const Duration(milliseconds: 700),
                      duration: const Duration(milliseconds: 400),
                      child: _buildMenuCard(
                        icon: Icons.group_rounded,
                        title: 'จัดการผู้ใช้งาน',
                        subtitle: 'จัดการบัญชีผู้ใช้และสิทธิ์',
                        color: AppTheme.warning,
                        onTap: () {
                          Navigator.pushNamed(context, '/user-management');
                        },
                      ),
                    ),

                    FadeInUp(
                      delay: const Duration(milliseconds: 800),
                      duration: const Duration(milliseconds: 400),
                      child: _buildMenuCard(
                        icon: Icons.assessment_rounded,
                        title: 'รายงานและสถิติ',
                        subtitle: 'ดูรายงานการเข้าออกและส่งออกข้อมูล',
                        color: AppTheme.success,
                        onTap: () {
                          Navigator.pushNamed(context, '/reports');
                        },
                      ),
                    ),

                    FadeInUp(
                      delay: const Duration(milliseconds: 900),
                      duration: const Duration(milliseconds: 400),
                      child: _buildMenuCard(
                        icon: Icons.history_rounded,
                        title: 'ประวัติเข้าออก',
                        subtitle: 'ดูประวัติการเข้าออกทั้งหมด',
                        color: AppTheme.info,
                        onTap: () {
                          Navigator.pushNamed(context, '/access-history');
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return CustomCard(
      onTap: onTap,
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: color,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTheme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 20,
            color: AppTheme.grey,
          ),
        ],
      ),
    );
  }
}