class UserModel {
  final int? id;
  final String username;
  final String passwordHash;
  final String fullName;
  final String role; // 'admin' or 'user'
  final String? email;
  final String? phone;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isActive;

  UserModel({
    this.id,
    required this.username,
    required this.passwordHash,
    required this.fullName,
    this.role = 'user',
    this.email,
    this.phone,
    this.createdAt,
    this.updatedAt,
    this.isActive = true,
  });

  // Convert from JSON (Database)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int?,
      username: json['username'] as String,
      passwordHash: json['password_hash'] as String,
      fullName: json['full_name'] as String,
      role: json['role'] as String? ?? 'user',
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'].toString())
          : null,
      isActive: json['is_active'] == 1 || json['is_active'] == true,
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'password_hash': passwordHash,
      'full_name': fullName,
      'role': role,
      'email': email,
      'phone': phone,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_active': isActive ? 1 : 0,
    };
  }

  // Copy with
  UserModel copyWith({
    int? id,
    String? username,
    String? passwordHash,
    String? fullName,
    String? role,
    String? email,
    String? phone,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }

  bool get isAdmin => role == 'admin';
  bool get isUser => role == 'user';

  @override
  String toString() {
    return 'UserModel(id: $id, username: $username, fullName: $fullName, role: $role)';
  }
}

class VillageModel {
  final int? id;
  final String villageCode;
  final String villageName;
  final String? address;
  final String? province;
  final String? district;
  final String? phone;
  final int? adminUserId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isActive;

  VillageModel({
    this.id,
    required this.villageCode,
    required this.villageName,
    this.address,
    this.province,
    this.district,
    this.phone,
    this.adminUserId,
    this.createdAt,
    this.updatedAt,
    this.isActive = true,
  });

  factory VillageModel.fromJson(Map<String, dynamic> json) {
    return VillageModel(
      id: json['id'] as int?,
      villageCode: json['village_code'] as String,
      villageName: json['village_name'] as String,
      address: json['address'] as String?,
      province: json['province'] as String?,
      district: json['district'] as String?,
      phone: json['phone'] as String?,
      adminUserId: json['admin_user_id'] as int?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'].toString())
          : null,
      isActive: json['is_active'] == 1 || json['is_active'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'village_code': villageCode,
      'village_name': villageName,
      'address': address,
      'province': province,
      'district': district,
      'phone': phone,
      'admin_user_id': adminUserId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_active': isActive ? 1 : 0,
    };
  }

  VillageModel copyWith({
    int? id,
    String? villageCode,
    String? villageName,
    String? address,
    String? province,
    String? district,
    String? phone,
    int? adminUserId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) {
    return VillageModel(
      id: id ?? this.id,
      villageCode: villageCode ?? this.villageCode,
      villageName: villageName ?? this.villageName,
      address: address ?? this.address,
      province: province ?? this.province,
      district: district ?? this.district,
      phone: phone ?? this.phone,
      adminUserId: adminUserId ?? this.adminUserId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
    );
  }
}

class ResidentModel {
  final int? id;
  final int villageId;
  final String? citizenId;
  final String fullName;
  final String? houseNumber;
  final String? phone;
  final String? vehiclePlate;
  final String? photoUrl;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isActive;

  ResidentModel({
    this.id,
    required this.villageId,
    this.citizenId,
    required this.fullName,
    this.houseNumber,
    this.phone,
    this.vehiclePlate,
    this.photoUrl,
    this.createdAt,
    this.updatedAt,
    this.isActive = true,
  });

  factory ResidentModel.fromJson(Map<String, dynamic> json) {
    return ResidentModel(
      id: json['id'] as int?,
      villageId: json['village_id'] as int,
      citizenId: json['citizen_id'] as String?,
      fullName: json['full_name'] as String,
      houseNumber: json['house_number'] as String?,
      phone: json['phone'] as String?,
      vehiclePlate: json['vehicle_plate'] as String?,
      photoUrl: json['photo_url'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'].toString())
          : null,
      isActive: json['is_active'] == 1 || json['is_active'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'village_id': villageId,
      'citizen_id': citizenId,
      'full_name': fullName,
      'house_number': houseNumber,
      'phone': phone,
      'vehicle_plate': vehiclePlate,
      'photo_url': photoUrl,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_active': isActive ? 1 : 0,
    };
  }
}

class VisitorModel {
  final int? id;
  final String fullName;
  final String? citizenId;
  final String? phone;
  final String? vehiclePlate;
  final String? photoUrl;
  final String? purpose;
  final DateTime? createdAt;

  VisitorModel({
    this.id,
    required this.fullName,
    this.citizenId,
    this.phone,
    this.vehiclePlate,
    this.photoUrl,
    this.purpose,
    this.createdAt,
  });

  factory VisitorModel.fromJson(Map<String, dynamic> json) {
    return VisitorModel(
      id: json['id'] as int?,
      fullName: json['full_name'] as String,
      citizenId: json['citizen_id'] as String?,
      phone: json['phone'] as String?,
      vehiclePlate: json['vehicle_plate'] as String?,
      photoUrl: json['photo_url'] as String?,
      purpose: json['purpose'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'citizen_id': citizenId,
      'phone': phone,
      'vehicle_plate': vehiclePlate,
      'photo_url': photoUrl,
      'purpose': purpose,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}

class AccessLogModel {
  final int? id;
  final int villageId;
  final int? residentId;
  final int? visitorId;
  final String accessType; // 'resident' or 'visitor'
  final DateTime checkInTime;
  final DateTime? checkOutTime;
  final String? vehiclePlate;
  final String? purpose;
  final String? notes;
  final int? createdByUserId;
  final String? gateLocation;

  // Additional fields for display
  final String? personName;
  final String? villageName;

  AccessLogModel({
    this.id,
    required this.villageId,
    this.residentId,
    this.visitorId,
    required this.accessType,
    required this.checkInTime,
    this.checkOutTime,
    this.vehiclePlate,
    this.purpose,
    this.notes,
    this.createdByUserId,
    this.gateLocation,
    this.personName,
    this.villageName,
  });

  factory AccessLogModel.fromJson(Map<String, dynamic> json) {
    return AccessLogModel(
      id: json['id'] as int?,
      villageId: json['village_id'] as int,
      residentId: json['resident_id'] as int?,
      visitorId: json['visitor_id'] as int?,
      accessType: json['access_type'] as String,
      checkInTime: DateTime.parse(json['check_in_time'].toString()),
      checkOutTime: json['check_out_time'] != null
          ? DateTime.parse(json['check_out_time'].toString())
          : null,
      vehiclePlate: json['vehicle_plate'] as String?,
      purpose: json['purpose'] as String?,
      notes: json['notes'] as String?,
      createdByUserId: json['created_by_user_id'] as int?,
      gateLocation: json['gate_location'] as String?,
      personName: json['person_name'] as String?,
      villageName: json['village_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'village_id': villageId,
      'resident_id': residentId,
      'visitor_id': visitorId,
      'access_type': accessType,
      'check_in_time': checkInTime.toIso8601String(),
      'check_out_time': checkOutTime?.toIso8601String(),
      'vehicle_plate': vehiclePlate,
      'purpose': purpose,
      'notes': notes,
      'created_by_user_id': createdByUserId,
      'gate_location': gateLocation,
    };
  }

  bool get isCheckedOut => checkOutTime != null;
  bool get isResident => accessType == 'resident';
  bool get isVisitor => accessType == 'visitor';
}