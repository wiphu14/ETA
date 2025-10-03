import 'package:mysql1/mysql1.dart';

class DatabaseConfig {
  // ตั้งค่าการเชื่อมต่อ MySQL
  static const String host = 'YOUR_HOST'; // เช่น 'example.com' หรือ IP
  static const int port = 3306;
  static const String user = 'YOUR_USERNAME';
  static const String password = 'YOUR_PASSWORD';
  static const String db = 'village_access_db';

  // สร้าง Connection Pool
  static Future<MySqlConnection> getConnection() async {
    try {
      final conn = await MySqlConnection.connect(
        ConnectionSettings(
          host: host,
          port: port,
          user: user,
          password: password,
          db: db,
          timeout: const Duration(seconds: 10),
        ),
      );
      return conn;
    } catch (e) {
      throw Exception('ไม่สามารถเชื่อมต่อฐานข้อมูลได้: $e');
    }
  }

  // สร้างตารางทั้งหมด
  static Future<void> createTables() async {
    final conn = await getConnection();
    
    try {
      // ตาราง users
      await conn.query('''
        CREATE TABLE IF NOT EXISTS users (
          id INT AUTO_INCREMENT PRIMARY KEY,
          username VARCHAR(50) UNIQUE NOT NULL,
          password_hash VARCHAR(255) NOT NULL,
          full_name VARCHAR(100) NOT NULL,
          role ENUM('admin', 'user') DEFAULT 'user',
          email VARCHAR(100),
          phone VARCHAR(20),
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
          updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
          is_active BOOLEAN DEFAULT TRUE,
          INDEX idx_username (username),
          INDEX idx_role (role)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
      ''');

      // ตาราง villages
      await conn.query('''
        CREATE TABLE IF NOT EXISTS villages (
          id INT AUTO_INCREMENT PRIMARY KEY,
          village_code VARCHAR(20) UNIQUE NOT NULL,
          village_name VARCHAR(100) NOT NULL,
          address TEXT,
          province VARCHAR(100),
          district VARCHAR(100),
          phone VARCHAR(20),
          admin_user_id INT,
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
          updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
          is_active BOOLEAN DEFAULT TRUE,
          FOREIGN KEY (admin_user_id) REFERENCES users(id) ON DELETE SET NULL,
          INDEX idx_village_code (village_code),
          INDEX idx_admin_user_id (admin_user_id)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
      ''');

      // ตาราง residents
      await conn.query('''
        CREATE TABLE IF NOT EXISTS residents (
          id INT AUTO_INCREMENT PRIMARY KEY,
          village_id INT NOT NULL,
          citizen_id VARCHAR(13),
          full_name VARCHAR(100) NOT NULL,
          house_number VARCHAR(20),
          phone VARCHAR(20),
          vehicle_plate VARCHAR(20),
          photo_url TEXT,
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
          updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
          is_active BOOLEAN DEFAULT TRUE,
          FOREIGN KEY (village_id) REFERENCES villages(id) ON DELETE CASCADE,
          INDEX idx_village_id (village_id),
          INDEX idx_citizen_id (citizen_id),
          INDEX idx_full_name (full_name)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
      ''');

      // ตาราง visitors
      await conn.query('''
        CREATE TABLE IF NOT EXISTS visitors (
          id INT AUTO_INCREMENT PRIMARY KEY,
          full_name VARCHAR(100) NOT NULL,
          citizen_id VARCHAR(13),
          phone VARCHAR(20),
          vehicle_plate VARCHAR(20),
          photo_url TEXT,
          purpose TEXT,
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
          INDEX idx_citizen_id (citizen_id),
          INDEX idx_phone (phone)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
      ''');

      // ตาราง access_logs
      await conn.query('''
        CREATE TABLE IF NOT EXISTS access_logs (
          id INT AUTO_INCREMENT PRIMARY KEY,
          village_id INT NOT NULL,
          resident_id INT,
          visitor_id INT,
          access_type ENUM('resident', 'visitor') NOT NULL,
          check_in_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
          check_out_time TIMESTAMP NULL,
          vehicle_plate VARCHAR(20),
          purpose TEXT,
          notes TEXT,
          created_by_user_id INT,
          gate_location VARCHAR(50),
          FOREIGN KEY (village_id) REFERENCES villages(id) ON DELETE CASCADE,
          FOREIGN KEY (resident_id) REFERENCES residents(id) ON DELETE SET NULL,
          FOREIGN KEY (visitor_id) REFERENCES visitors(id) ON DELETE SET NULL,
          FOREIGN KEY (created_by_user_id) REFERENCES users(id) ON DELETE SET NULL,
          INDEX idx_village_id (village_id),
          INDEX idx_check_in_time (check_in_time),
          INDEX idx_access_type (access_type),
          INDEX idx_resident_id (resident_id),
          INDEX idx_visitor_id (visitor_id)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
      ''');

      print('สร้างตารางทั้งหมดสำเร็จ');

      // สร้าง Admin User เริ่มต้น (password: admin123)
      await conn.query('''
        INSERT IGNORE INTO users (username, password_hash, full_name, role, email)
        VALUES (
          'admin',
          '\$2a\$10\$rEwvH8V6VBSIGVkX8YK5.O7h5tVqGH3qJ9M4vKNXKCpLHXKxWxKYi',
          'ผู้ดูแลระบบ',
          'admin',
          'admin@village-system.com'
        )
      ''');

    } catch (e) {
      print('เกิดข้อผิดพลาดในการสร้างตาราง: $e');
      rethrow;
    } finally {
      await conn.close();
    }
  }

  // ฟังก์ชันทดสอบการเชื่อมต่อ
  static Future<bool> testConnection() async {
    try {
      final conn = await getConnection();
      await conn.close();
      return true;
    } catch (e) {
      print('การทดสอบการเชื่อมต่อล้มเหลว: $e');
      return false;
    }
  }
}

// SQL Scripts สำหรับสร้างฐานข้อมูล (ใช้งานผ่าน phpMyAdmin หรือ MySQL Workbench)
class DatabaseScripts {
  static const String createDatabase = '''
    CREATE DATABASE IF NOT EXISTS village_access_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
  ''';

  // View สำหรับสถิติ
  static const String createViewDailyStats = '''
    CREATE OR REPLACE VIEW daily_access_stats AS
    SELECT 
      DATE(check_in_time) as access_date,
      village_id,
      access_type,
      COUNT(*) as total_entries,
      COUNT(check_out_time) as total_exits
    FROM access_logs
    GROUP BY DATE(check_in_time), village_id, access_type;
  ''';

  static const String createViewVillageStats = '''
    CREATE OR REPLACE VIEW village_statistics AS
    SELECT 
      v.id,
      v.village_name,
      v.village_code,
      COUNT(DISTINCT r.id) as total_residents,
      COUNT(DISTINCT al.id) as total_access_logs,
      COUNT(DISTINCT CASE WHEN al.check_in_time >= CURDATE() THEN al.id END) as today_entries
    FROM villages v
    LEFT JOIN residents r ON v.id = r.village_id AND r.is_active = TRUE
    LEFT JOIN access_logs al ON v.id = al.village_id
    WHERE v.is_active = TRUE
    GROUP BY v.id, v.village_name, v.village_code;
  ''';
}