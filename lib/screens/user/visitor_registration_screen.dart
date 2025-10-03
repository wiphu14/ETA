import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../config/theme_config.dart';
import '../../services/access_log_service.dart';
import '../../services/resident_service.dart';
import '../../services/village_service.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';
import '../../widgets/custom_widgets.dart';

class VisitorRegistrationScreen extends StatefulWidget {
  const VisitorRegistrationScreen({Key? key}) : super(key: key);

  @override
  State<VisitorRegistrationScreen> createState() => _VisitorRegistrationScreenState();
}

class _VisitorRegistrationScreenState extends State<VisitorRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _citizenIdController = TextEditingController();
  final _phoneController = TextEditingController();
  final _vehiclePlateController = TextEditingController();
  final _purposeController = TextEditingController();
  
  List<VillageModel> villages = [];
  VillageModel? selectedVillage;
  File? _photo;
  bool _isLoading = false;
  int? currentUserId;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _citizenIdController.dispose();
    _phoneController.dispose();
    _vehiclePlateController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final user = await AuthService.getCurrentUser();
    currentUserId = user?['id'];
    villages = await VillageService.getAllVillages(activeOnly: true);
    
    if (villages.isNotEmpty) {
      setState(() {
        selectedVillage = villages.first;
      });
    }
  }

  Future<void> _takePhoto() async {
    final ImagePicker picker = ImagePicker();
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded, color: AppTheme.primaryBlue),
                title: const Text('ถ่ายรูป'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.camera,
                    imageQuality: 80,
                  );
                  if (image != null) {
                    setState(() {
                      _photo = File(image.path);
                    });
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded, color: AppTheme.secondaryBlue),
                title: const Text('เลือกจากแกลเลอรี่'),
                onTap: () async {
                  Navigator.pop(context);
                  final XFile? image = await picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 80,
                  );
                  if (image != null) {
                    setState(() {
                      _photo = File(image.path);
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (selectedVillage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรุณาเลือกหมู่บ้าน'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    // 1. สร้างข้อมูลผู้มาติดต่อ
    final visitorResult = await VisitorService.createVisitor(
      fullName: _fullNameController.text.trim(),
      citizenId: _citizenIdController.text.trim().isEmpty
          ? null
          : _citizenIdController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      vehiclePlate: _vehiclePlateController.text.trim().isEmpty
          ? null
          : _vehiclePlateController.text.trim(),
      purpose: _purposeController.text.trim().isEmpty
          ? null
          : _purposeController.text.trim(),
      // TODO: Upload photo to server and get URL
    );

    if (!visitorResult['success']) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(visitorResult['message']),
            backgroundColor: AppTheme.error,
          ),
        );
      }
      return;
    }

    // 2. บันทึกเข้า
    final checkInResult = await AccessLogService.checkIn(
      villageId: selectedVillage!.id!,
      visitorId: visitorResult['id'],
      accessType: 'visitor',
      vehiclePlate: _vehiclePlateController.text.trim().isEmpty
          ? null
          : _vehiclePlateController.text.trim(),
      purpose: _purposeController.text.trim().isEmpty
          ? null
          : _purposeController.text.trim(),
      createdByUserId: currentUserId!,
    );

    setState(() => _isLoading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(checkInResult['message']),
          backgroundColor: checkInResult['success'] ? AppTheme.success : AppTheme.error,
        ),
      );

      if (checkInResult['success']) {
        // Clear form
        _formKey.currentState!.reset();
        _fullNameController.clear();
        _citizenIdController.clear();
        _phoneController.clear();
        _vehiclePlateController.clear();
        _purposeController.clear();
        setState(() {
          _photo = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text('ลงทะเบียนผู้มาติดต่อ'),
        elevation: 0,
        backgroundColor: AppTheme.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Card
              FadeInDown(
                duration: const Duration(milliseconds: 400),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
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
                          Icons.person_add_rounded,
                          color: AppTheme.primaryBlue,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ลงทะเบียนผู้มาติดต่อ',
                              style: AppTheme.textTheme.titleLarge?.copyWith(
                                color: AppTheme.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'กรอกข้อมูลเพื่อบันทึกเข้า',
                              style: AppTheme.textTheme.bodyMedium?.copyWith(
                                color: AppTheme.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Photo Section
              FadeInUp(
                delay: const Duration(milliseconds: 200),
                duration: const Duration(milliseconds: 400),
                child: CustomCard(
                  child: Column(
                    children: [
                      Text(
                        'รูปถ่าย',
                        style: AppTheme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: _takePhoto,
                        child: Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            color: AppTheme.lightBlue,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppTheme.primaryBlue,
                              width: 2,
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: _photo == null
                              ? Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.camera_alt_rounded,
                                      size: 48,
                                      color: AppTheme.primaryBlue,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'แตะเพื่อถ่ายรูป',
                                      style: AppTheme.textTheme.bodySmall?.copyWith(
                                        color: AppTheme.primaryBlue,
                                      ),
                                    ),
                                  ],
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.file(
                                    _photo!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                        ),
                      ),
                      if (_photo != null) ...[
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: () => setState(() => _photo = null),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('ลบรูป'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.error,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Village Selector
              FadeInUp(
                delay: const Duration(milliseconds: 300),
                duration: const Duration(milliseconds: 400),
                child: CustomCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'หมู่บ้าน *',
                        style: AppTheme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppTheme.borderGrey),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<VillageModel>(
                            isExpanded: true,
                            value: selectedVillage,
                            hint: const Text('เลือกหมู่บ้าน'),
                            items: villages.map((village) {
                              return DropdownMenuItem(
                                value: village,
                                child: Text(village.villageName),
                              );
                            }).toList(),
                            onChanged: (village) {
                              setState(() {
                                selectedVillage = village;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Form Fields
              FadeInUp(
                delay: const Duration(milliseconds: 400),
                duration: const Duration(milliseconds: 400),
                child: CustomCard(
                  child: Column(
                    children: [
                      CustomTextField(
                        controller: _fullNameController,
                        label: 'ชื่อ-นามสกุล *',
                        prefixIcon: Icons.person_rounded,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'กรุณากรอกชื่อ-นามสกุล';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      CustomTextField(
                        controller: _citizenIdController,
                        label: 'เลขบัตรประชาชน',
                        prefixIcon: Icons.credit_card_rounded,
                        keyboardType: TextInputType.number,
                        hint: '1234567890123',
                      ),
                      const SizedBox(height: 16),
                      
                      CustomTextField(
                        controller: _phoneController,
                        label: 'เบอร์โทร',
                        prefixIcon: Icons.phone_rounded,
                        keyboardType: TextInputType.phone,
                        hint: '0812345678',
                      ),
                      const SizedBox(height: 16),
                      
                      CustomTextField(
                        controller: _vehiclePlateController,
                        label: 'ทะเบียนรถ',
                        prefixIcon: Icons.directions_car_rounded,
                        hint: 'กก-1234',
                      ),
                      const SizedBox(height: 16),
                      
                      CustomTextField(
                        controller: _purposeController,
                        label: 'วัตถุประสงค์ *',
                        prefixIcon: Icons.description_rounded,
                        maxLines: 3,
                        hint: 'มาติดต่อ...',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'กรุณากรอกวัตถุประสงค์';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Submit Button
              FadeInUp(
                delay: const Duration(milliseconds: 500),
                duration: const Duration(milliseconds: 400),
                child: CustomButton(
                  text: 'บันทึกและเข้า',
                  onPressed: _handleSubmit,
                  isLoading: _isLoading,
                  icon: Icons.check_circle_rounded,
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}