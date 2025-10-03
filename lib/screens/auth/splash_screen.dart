import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../config/theme_config.dart';
import '../../services/auth_service.dart';
import '../../config/database_config.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    // แสดง Splash Screen อย่างน้อย 2 วินาที
    await Future.delayed(const Duration(seconds: 2));

    // ทดสอบการเชื่อมต่อฐานข้อมูล
    try {
      final isConnected = await DatabaseConfig.testConnection();
      
      if (!isConnected) {
        if (mounted) {
          _showErrorDialog(
            'ไม่สามารถเชื่อมต่อฐานข้อมูลได้',
            'กรุณาตรวจสอบการตั้งค่าการเชื่อมต่อในไฟล์ database_config.dart',
          );
        }
        return;
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog(
          'เกิดข้อผิดพลาด',
          'ไม่สามารถเชื่อมต่อฐานข้อมูลได้: $e',
        );
      }
      return;
    }

    // ตรวจสอบสถานะการล็อกอิน
    final isLoggedIn = await AuthService.isLoggedIn();

    if (!mounted) return;

    if (isLoggedIn) {
      // ตรวจสอบ role และนำทางไปหน้าที่เหมาะสม
      final isAdmin = await AuthService.isAdmin();
      
      if (isAdmin) {
        Navigator.pushReplacementNamed(context, '/admin-dashboard');
      } else {
        Navigator.pushReplacementNamed(context, '/user-dashboard');
      }
    } else {
      // ไปหน้า Login
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: AppTheme.error),
            const SizedBox(width: 8),
            Text(title, style: AppTheme.textTheme.headlineSmall),
          ],
        ),
        content: Text(
          message,
          style: AppTheme.textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _initialize(); // ลองใหม่
            },
            child: const Text('ลองอีกครั้ง'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppTheme.primaryBlue,
              AppTheme.secondaryBlue,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo Animation
              ZoomIn(
                duration: const Duration(milliseconds: 800),
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 30,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.home_work_rounded,
                    size: 70,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // App Name
              FadeInUp(
                delay: const Duration(milliseconds: 400),
                duration: const Duration(milliseconds: 600),
                child: Text(
                  'ระบบเข้าออกหมู่บ้าน',
                  style: AppTheme.textTheme.displaySmall?.copyWith(
                    color: AppTheme.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              
              const SizedBox(height: 8),
              
              FadeInUp(
                delay: const Duration(milliseconds: 600),
                duration: const Duration(milliseconds: 600),
                child: Text(
                  'Village Access Control System',
                  style: AppTheme.textTheme.bodyLarge?.copyWith(
                    color: AppTheme.white.withOpacity(0.9),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              
              const SizedBox(height: 60),
              
              // Loading Indicator
              FadeInUp(
                delay: const Duration(milliseconds: 800),
                duration: const Duration(milliseconds: 600),
                child: Column(
                  children: [
                    SizedBox(
                      width: 50,
                      height: 50,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.white.withOpacity(0.9),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'กำลังเริ่มต้นระบบ...',
                      style: AppTheme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 100),
              
              // Version
              FadeInUp(
                delay: const Duration(milliseconds: 1000),
                duration: const Duration(milliseconds: 600),
                child: Text(
                  'Version 1.0.0',
                  style: AppTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.white.withOpacity(0.7),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}