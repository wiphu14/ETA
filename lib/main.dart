import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'config/theme_config.dart';
import 'services/auth_service.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/village_management_screen.dart';
import 'screens/user/user_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // ตั้งค่า Orientation แนวตั้งเท่านั้น (สำหรับ Mobile)
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ตั้งค่า Status Bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ระบบเข้าออกหมู่บ้าน',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      
      // กำหนด Route
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/login': (context) => const LoginScreen(),
        '/admin-dashboard': (context) => const AdminDashboardScreen(),
        '/user-dashboard': (context) => const UserDashboardScreen(),
        // เพิ่ม routes อื่นๆ ตามต้องการ
    //   '/village-management': (context) => const VillageManagementScreen(),
        // '/user-management': (context) => const UserManagementScreen(),
        // '/reports': (context) => const ReportsScreen(),
        // '/check-in-out': (context) => const CheckInOutScreen(),
        // '/visitor-registration': (context) => const VisitorRegistrationScreen(),
        // '/access-history': (context) => const AccessHistoryScreen(),
      },
    );
  }
}