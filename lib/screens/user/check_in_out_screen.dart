import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../../config/theme_config.dart';
import '../../services/access_log_service.dart';
import '../../services/resident_service.dart';
import '../../services/village_service.dart';
import '../../services/auth_service.dart';
import '../../models/user_model.dart';
import '../../widgets/custom_widgets.dart';

class CheckInOutScreen extends StatefulWidget {
  const CheckInOutScreen({super.key});

  @override
  State<CheckInOutScreen> createState() => _CheckInOutScreenState();
}

class _CheckInOutScreenState extends State<CheckInOutScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  List<ResidentModel> searchResults = [];
  List<VillageModel> villages = [];
  VillageModel? selectedVillage;
  bool isSearching = false;
  int? currentUserId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadInitialData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final user = await AuthService.getCurrentUser();
    currentUserId = user?['id'];
    villages = await VillageService.getAllVillages(activeOnly: true);
    
    if (villages.isNotEmpty && mounted) {
      setState(() {
        selectedVillage = villages.first;
      });
    }
  }

  Future<void> _searchResident(String keyword) async {
    if (keyword.length < 2) {
      setState(() {
        searchResults = [];
      });
      return;
    }

    setState(() => isSearching = true);

    searchResults = await ResidentService.searchResidents(
      keyword: keyword,
      villageId: selectedVillage?.id,
    );

    setState(() => isSearching = false);
  }

  void _showCheckInDialog(ResidentModel resident) {
    showDialog(
      context: context,
      builder: (context) => CheckInDialog(
        resident: resident,
        villageId: selectedVillage!.id!,
        currentUserId: currentUserId!,
        onSuccess: () {
          _searchController.clear();
          setState(() {
            searchResults = [];
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('บันทึกเข้าสำเร็จ'),
              backgroundColor: AppTheme.success,
            ),
          );
        },
      ),
    );
  }

  void _openQRScanner() {
    if (selectedVillage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรุณาเลือกหมู่บ้านก่อน'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QRScannerScreen(
          villageId: selectedVillage!.id!,
          currentUserId: currentUserId!,
          onSuccess: () {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('บันทึกเข้าสำเร็จ'),
                  backgroundColor: AppTheme.success,
                ),
              );
            }
          },
        ),
      ),
    );
  }

  void _openBarcodeScanner() {
    if (selectedVillage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรุณาเลือกหมู่บ้านก่อน'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BarcodeScannerScreen(
          villageId: selectedVillage!.id!,
          currentUserId: currentUserId!,
          onSuccess: () {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('พบข้อมูลทะเบียนรถ'),
                  backgroundColor: AppTheme.success,
                ),
              );
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text('บันทึกเข้า-ออก'),
        elevation: 0,
        backgroundColor: AppTheme.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryBlue,
          unselectedLabelColor: AppTheme.grey,
          indicatorColor: AppTheme.primaryBlue,
          tabs: const [
            Tab(text: 'ค้นหา', icon: Icon(Icons.search_rounded, size: 20)),
            Tab(text: 'QR Code', icon: Icon(Icons.qr_code_scanner_rounded, size: 20)),
            Tab(text: 'Barcode', icon: Icon(Icons.document_scanner_rounded, size: 20)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildSearchTab(),
          _buildQRTab(),
          _buildBarcodeTab(),
        ],
      ),
    );
  }

  Widget _buildSearchTab() {
    return Column(
      children: [
        // Village Selector
        Container(
          color: AppTheme.white,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_city_rounded, size: 20, color: AppTheme.primaryBlue),
                  const SizedBox(width: 8),
                  Text(
                    'เลือกหมู่บ้าน',
                    style: AppTheme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.borderGrey),
                  borderRadius: BorderRadius.circular(12),
                  color: AppTheme.white,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<VillageModel>(
                    isExpanded: true,
                    value: selectedVillage,
                    hint: const Text('เลือกหมู่บ้าน'),
                    icon: const Icon(Icons.keyboard_arrow_down_rounded),
                    items: villages.map((village) {
                      return DropdownMenuItem(
                        value: village,
                        child: Text(village.villageName),
                      );
                    }).toList(),
                    onChanged: (village) {
                      setState(() {
                        selectedVillage = village;
                        _searchController.clear();
                        searchResults = [];
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        ),

        const Divider(height: 1),

        // Search Bar
        Container(
          color: AppTheme.white,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.person_search_rounded, size: 20, color: AppTheme.primaryBlue),
                  const SizedBox(width: 8),
                  Text(
                    'ค้นหาผู้อยู่อาศัย',
                    style: AppTheme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _searchController,
                onChanged: _searchResident,
                style: AppTheme.textTheme.bodyLarge,
                decoration: InputDecoration(
                  hintText: 'พิมพ์ชื่อ, เบอร์โทร, ทะเบียนรถ...',
                  prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.primaryBlue),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, color: AppTheme.grey),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              searchResults = [];
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppTheme.lightGrey,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ],
          ),
        ),

        // Search Results
        Expanded(
          child: isSearching
              ? const LoadingWidget(message: 'กำลังค้นหา...')
              : searchResults.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FadeInDown(
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: AppTheme.lightBlue,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: const Icon(
                                Icons.person_search_rounded,
                                size: 60,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          FadeInUp(
                            delay: const Duration(milliseconds: 200),
                            child: Text(
                              _searchController.text.isEmpty
                                  ? 'ค้นหาผู้อยู่อาศัย'
                                  : 'ไม่พบข้อมูล',
                              style: AppTheme.textTheme.headlineSmall,
                            ),
                          ),
                          const SizedBox(height: 8),
                          FadeInUp(
                            delay: const Duration(milliseconds: 400),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 32),
                              child: Text(
                                _searchController.text.isEmpty
                                    ? 'พิมพ์ชื่อ, เบอร์โทร หรือทะเบียนรถ\nเพื่อค้นหาผู้อยู่อาศัย'
                                    : 'ลองค้นหาด้วยคำอื่น หรือ\nใช้ QR Code Scanner',
                                style: AppTheme.textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.grey,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: searchResults.length,
                      itemBuilder: (context, index) {
                        final resident = searchResults[index];
                        return FadeInUp(
                          delay: Duration(milliseconds: 50 * index),
                          duration: const Duration(milliseconds: 300),
                          child: _buildResidentCard(resident),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildQRTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FadeInDown(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: const Icon(
                  Icons.qr_code_scanner_rounded,
                  size: 100,
                  color: AppTheme.white,
                ),
              ),
            ),
            const SizedBox(height: 32),
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: Text(
                'สแกน QR Code',
                style: AppTheme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 12),
            FadeInUp(
              delay: const Duration(milliseconds: 400),
              child: Text(
                'นำกล้องไปสแกน QR Code\nของผู้อยู่อาศัยเพื่อบันทึกเข้า-ออก',
                style: AppTheme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 32),
            FadeInUp(
              delay: const Duration(milliseconds: 600),
              child: CustomButton(
                text: 'เปิดกล้องสแกน',
                                  onPressed: selectedVillage == null ? () {} : _openQRScanner,
                icon: Icons.camera_alt_rounded,
                width: 250,
              ),
            ),
            if (selectedVillage == null) ...[
              const SizedBox(height: 16),
              Text(
                'กรุณาเลือกหมู่บ้านก่อน',
                style: AppTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.error,
                ),
              ),
            ],
            const SizedBox(height: 24),
            FadeInUp(
              delay: const Duration(milliseconds: 800),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.lightBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      color: AppTheme.primaryBlue,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'QR Code สามารถหาได้จากหน้า\n"จัดการผู้อยู่อาศัย"',
                        style: AppTheme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarcodeTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FadeInDown(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppTheme.warning, Colors.orange],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: const Icon(
                  Icons.document_scanner_rounded,
                  size: 100,
                  color: AppTheme.white,
                ),
              ),
            ),
            const SizedBox(height: 32),
            FadeInUp(
              delay: const Duration(milliseconds: 200),
              child: Text(
                'สแกนบาร์โค้ดทะเบียนรถ',
                style: AppTheme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 12),
            FadeInUp(
              delay: const Duration(milliseconds: 400),
              child: Text(
                'สแกนบาร์โค้ดบนทะเบียนรถ\nเพื่อค้นหาผู้อยู่อาศัยอัตโนมัติ',
                style: AppTheme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 32),
            FadeInUp(
              delay: const Duration(milliseconds: 600),
              child: CustomButton(
                text: 'เปิดกล้องสแกน',
                                  onPressed: selectedVillage == null ? () {} : _openBarcodeScanner,
                icon: Icons.camera_alt_rounded,
                backgroundColor: AppTheme.warning,
                width: 250,
              ),
            ),
            if (selectedVillage == null) ...[
              const SizedBox(height: 16),
              Text(
                'กรุณาเลือกหมู่บ้านก่อน',
                style: AppTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.error,
                ),
              ),
            ],
            const SizedBox(height: 24),
            FadeInUp(
              delay: const Duration(milliseconds: 800),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.tips_and_updates_rounded,
                      color: AppTheme.warning,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'สำหรับทะเบียนรถที่มีบาร์โค้ด\nสามารถสแกนเพื่อค้นหาได้เลย',
                        style: AppTheme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResidentCard(ResidentModel resident) {
    return CustomCard(
      onTap: () => _showCheckInDialog(resident),
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: AppTheme.white,
              size: 32,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  resident.fullName,
                  style: AppTheme.textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                if (resident.houseNumber != null)
                  Row(
                    children: [
                      const Icon(Icons.home_rounded, size: 14, color: AppTheme.grey),
                      const SizedBox(width: 4),
                      Text(
                        'บ้านเลขที่: ${resident.houseNumber}',
                        style: AppTheme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                if (resident.phone != null)
                  Row(
                    children: [
                      const Icon(Icons.phone_rounded, size: 14, color: AppTheme.grey),
                      const SizedBox(width: 4),
                      Text(
                        resident.phone!,
                        style: AppTheme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                if (resident.vehiclePlate != null)
                  Row(
                    children: [
                      const Icon(Icons.directions_car_rounded, size: 14, color: AppTheme.primaryBlue),
                      const SizedBox(width: 4),
                      Text(
                        resident.vehiclePlate!,
                        style: AppTheme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.login_rounded,
              color: AppTheme.success,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }
}

// ========== Check In Dialog ==========
class CheckInDialog extends StatefulWidget {
  final ResidentModel resident;
  final int villageId;
  final int currentUserId;
  final VoidCallback onSuccess;

  const CheckInDialog({
    super.key,
    required this.resident,
    required this.villageId,
    required this.currentUserId,
    required this.onSuccess,
  }) : super();

  @override
  State<CheckInDialog> createState() => _CheckInDialogState();
}

class _CheckInDialogState extends State<CheckInDialog> {
  final _vehiclePlateController = TextEditingController();
  final _purposeController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _vehiclePlateController.text = widget.resident.vehiclePlate ?? '';
  }

  @override
  void dispose() {
    _vehiclePlateController.dispose();
    _purposeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleCheckIn() async {
    setState(() => _isLoading = true);

    final result = await AccessLogService.checkIn(
      villageId: widget.villageId,
      residentId: widget.resident.id,
      accessType: 'resident',
      vehiclePlate: _vehiclePlateController.text.trim().isEmpty
          ? null
          : _vehiclePlateController.text.trim(),
      purpose: _purposeController.text.trim().isEmpty
          ? null
          : _purposeController.text.trim(),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdByUserId: widget.currentUserId,
    );

    setState(() => _isLoading = false);

    if (mounted) {
      Navigator.pop(context);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                result['success'] ? Icons.check_circle_rounded : Icons.error_rounded,
                color: AppTheme.white,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(result['message'])),
            ],
          ),
          backgroundColor: result['success'] ? AppTheme.success : AppTheme.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );

      if (result['success']) {
        widget.onSuccess();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.success, Colors.green],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.login_rounded,
                      color: AppTheme.success,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'บันทึกเข้า',
                          style: AppTheme.textTheme.titleLarge?.copyWith(
                            color: AppTheme.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.resident.fullName,
                          style: AppTheme.textTheme.bodyMedium?.copyWith(
                            color: AppTheme.white.withOpacity(0.9),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: AppTheme.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Form
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Current Time
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.lightBlue,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            color: AppTheme.primaryBlue,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'เวลา: ${DateFormat('HH:mm:ss').format(DateTime.now())}',
                            style: AppTheme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                    
                    CustomTextField(
                      controller: _vehiclePlateController,
                      label: 'ทะเบียนรถ',
                      prefixIcon: Icons.directions_car_rounded,
                      hint: 'เช่น กก-1234',
                    ),
                    const SizedBox(height: 16),
                    
                    CustomTextField(
                      controller: _purposeController,
                      label: 'วัตถุประสงค์',
                      prefixIcon: Icons.description_rounded,
                      maxLines: 2,
                      hint: 'ระบุวัตถุประสงค์ (ถ้ามี)',
                    ),
                    const SizedBox(height: 16),
                    
                    CustomTextField(
                      controller: _notesController,
                      label: 'หมายเหตุ',
                      prefixIcon: Icons.note_rounded,
                      maxLines: 2,
                      hint: 'หมายเหตุเพิ่มเติม (ถ้ามี)',
                    ),
                    const SizedBox(height: 24),
                    
                    CustomButton(
                      text: 'บันทึกเข้า',
                      onPressed: _handleCheckIn,
                      isLoading: _isLoading,
                      icon: Icons.check_circle_rounded,
                      backgroundColor: AppTheme.success,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ========== QR Scanner Screen ==========
class QRScannerScreen extends StatefulWidget {
  final int villageId;
  final int currentUserId;
  final VoidCallback onSuccess;

  const QRScannerScreen({
    super.key,
    required this.villageId,
    required this.currentUserId,
    required this.onSuccess,
  });

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  QRViewController? controller;
  bool isProcessing = false;
  bool flashOn = false;

  @override
  void reassemble() {
    super.reassemble();
    if (Platform.isAndroid) {
      controller?.pauseCamera();
    }
    controller?.resumeCamera();
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) {
      if (!isProcessing && scanData.code != null) {
        _processQRCode(scanData.code!);
      }
    });
  }

  Future<void> _processQRCode(String code) async {
    setState(() => isProcessing = true);
    controller?.pauseCamera();

    // QR Code format: "RESIDENT:ID"
    if (code.startsWith('RESIDENT:')) {
      final residentId = int.tryParse(code.substring(9));
      if (residentId != null) {
        final resident = await ResidentService.getResidentById(residentId);
        
        if (resident != null && mounted) {
          // แสดง Dialog บันทึกเข้า
          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => CheckInDialog(
              resident: resident,
              villageId: widget.villageId,
              currentUserId: widget.currentUserId,
              onSuccess: () {
                widget.onSuccess();
                Navigator.pop(context); // ปิด Scanner
              },
            ),
          );
        } else {
          _showError('ไม่พบข้อมูลผู้อยู่อาศัย');
        }
      } else {
        _showError('QR Code ไม่ถูกต้อง');
      }
    } else {
      _showError('QR Code ไม่ถูกต้อง\nกรุณาใช้ QR Code จากระบบเท่านั้น');
    }

    if (mounted) {
      setState(() => isProcessing = false);
      controller?.resumeCamera();
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_rounded, color: AppTheme.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _toggleFlash() {
    controller?.toggleFlash();
    setState(() => flashOn = !flashOn);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // QR View
          QRView(
            key: qrKey,
            onQRViewCreated: _onQRViewCreated,
            overlay: QrScannerOverlayShape(
              borderColor: AppTheme.primaryBlue,
              borderRadius: 20,
              borderLength: 40,
              borderWidth: 8,
              cutOutSize: MediaQuery.of(context).size.width * 0.7,
            ),
          ),
          
          // Top Bar
          SafeArea(
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Back Button
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const Spacer(),
                  // Flash Button
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: Icon(
                        flashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                        color: Colors.white,
                      ),
                      onPressed: _toggleFlash,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Instructions
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withAlpha(204), // แทน withOpacity(0.8)
                  ],
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    const Icon(
                      Icons.qr_code_scanner_rounded,
                      color: Colors.white,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'จัดกล้องให้ QR Code อยู่ในกรอบ',
                      style: AppTheme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'ระบบจะสแกนอัตโนมัติเมื่อพบ QR Code',
                      style: AppTheme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Processing Overlay
          if (isProcessing)
            Container(
              color: Colors.black54,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(
                        color: AppTheme.primaryBlue,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'กำลังประมวลผล...',
                        style: AppTheme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ========== Barcode Scanner Screen ==========
class BarcodeScannerScreen extends StatefulWidget {
  final int villageId;
  final int currentUserId;
  final VoidCallback onSuccess;

  const BarcodeScannerScreen({
    super.key,
    required this.villageId,
    required this.currentUserId,
    required this.onSuccess,
  });

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'Barcode');
  QRViewController? controller;
  bool isProcessing = false;
  bool flashOn = false;

  @override
  void reassemble() {
    super.reassemble();
    if (Platform.isAndroid) {
      controller?.pauseCamera();
    }
    controller?.resumeCamera();
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) {
      if (!isProcessing && scanData.code != null) {
        _processBarcodeData(scanData.code!);
      }
    });
  }

  Future<void> _processBarcodeData(String code) async {
    setState(() => isProcessing = true);
    controller?.pauseCamera();

    // ค้นหาผู้อยู่อาศัยด้วยทะเบียนรถ
    final residents = await ResidentService.searchResidents(
      keyword: code,
      villageId: widget.villageId,
    );

    if (residents.isNotEmpty && mounted) {
      if (residents.length == 1) {
        // พบ 1 คน - แสดง Dialog บันทึกเข้า
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => CheckInDialog(
            resident: residents.first,
            villageId: widget.villageId,
            currentUserId: widget.currentUserId,
            onSuccess: () {
              widget.onSuccess();
              Navigator.pop(context); // ปิด Scanner
            },
          ),
        );
      } else {
        // พบหลายคน - ให้เลือก
        await _showResidentSelector(residents);
      }
    } else {
      _showError('ไม่พบผู้อยู่อาศัยที่มีทะเบียนรถ: $code');
    }

    if (mounted) {
      setState(() => isProcessing = false);
      controller?.resumeCamera();
    }
  }

  Future<void> _showResidentSelector(List<ResidentModel> residents) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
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
                      color: AppTheme.warning.withAlpha(25), // แทน withOpacity(0.1)
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.people_rounded,
                      color: AppTheme.warning,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'เลือกผู้อยู่อาศัย',
                          style: AppTheme.textTheme.headlineSmall,
                        ),
                        Text(
                          'พบ ${residents.length} คน',
                          style: AppTheme.textTheme.bodyMedium?.copyWith(
                            color: AppTheme.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: residents.length,
                itemBuilder: (context, index) {
                  final resident = residents[index];
                  return CustomCard(
                    onTap: () async {
                      Navigator.pop(context);
                      await showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => CheckInDialog(
                          resident: resident,
                          villageId: widget.villageId,
                          currentUserId: widget.currentUserId,
                          onSuccess: () {
                            widget.onSuccess();
                            Navigator.pop(context); // ปิด Scanner
                          },
                        ),
                      );
                    },
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: AppTheme.primaryGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.person_rounded,
                            color: AppTheme.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                resident.fullName,
                                style: AppTheme.textTheme.titleMedium,
                              ),
                              if (resident.houseNumber != null)
                                Text(
                                  'บ้านเลขที่: ${resident.houseNumber}',
                                  style: AppTheme.textTheme.bodySmall,
                                ),
                              if (resident.vehiclePlate != null)
                                Text(
                                  'ทะเบียน: ${resident.vehiclePlate}',
                                  style: AppTheme.textTheme.bodySmall?.copyWith(
                                    color: AppTheme.primaryBlue,
                                  ),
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
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_rounded, color: AppTheme.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: AppTheme.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _toggleFlash() {
    controller?.toggleFlash();
    setState(() => flashOn = !flashOn);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Scanner View
          QRView(
            key: qrKey,
            onQRViewCreated: _onQRViewCreated,
            overlay: QrScannerOverlayShape(
              borderColor: AppTheme.warning,
              borderRadius: 20,
              borderLength: 40,
              borderWidth: 8,
              cutOutSize: MediaQuery.of(context).size.width * 0.7,
              cutOutHeight: MediaQuery.of(context).size.height * 0.15,
            ),
          ),
          
          // Top Bar
          SafeArea(
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Back Button
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const Spacer(),
                  // Flash Button
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: Icon(
                        flashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                        color: Colors.white,
                      ),
                      onPressed: _toggleFlash,
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Instructions
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.8),
                  ],
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    const Icon(
                      Icons.document_scanner_rounded,
                      color: AppTheme.warning,
                      size: 48,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'สแกนบาร์โค้ดทะเบียนรถ',
                      style: AppTheme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'จัดกล้องให้บาร์โค้ดอยู่ในกรอบ\nระบบจะค้นหาผู้อยู่อาศัยอัตโนมัติ',
                      style: AppTheme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Processing Overlay
          if (isProcessing)
            Container(
              color: Colors.black54,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(
                        color: AppTheme.warning,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'กำลังค้นหา...',
                        style: AppTheme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}