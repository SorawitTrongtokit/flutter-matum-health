import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:geolocator/geolocator.dart';
import '../../models/house.dart';
import '../../models/resident.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_providers.dart';
import '../../theme/app_theme.dart';
import '../../utils/thai_date.dart';
import '../../widgets/app_card.dart';
import '../../widgets/age_group_badge.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/loading_spinner.dart';

class HouseDetailScreen extends ConsumerStatefulWidget {
  final String houseId;
  const HouseDetailScreen({super.key, required this.houseId});

  @override
  ConsumerState<HouseDetailScreen> createState() => _HouseDetailScreenState();
}

class _HouseDetailScreenState extends ConsumerState<HouseDetailScreen> {
  House? _house;
  List<ResidentWithAge> _residents = [];
  bool _loading = true;
  bool _gpsLoading = false;
  ({double lat, double lng})? _gps;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final volunteer = ref.read(authStateProvider).valueOrNull;
    if (volunteer == null) {
      if (mounted) context.go('/login');
      return;
    }

    final service = ref.read(supabaseServiceProvider);
    final house = await service.getHouseById(widget.houseId);
    if (house == null) {
      if (mounted) context.go('/volunteer');
      return;
    }

    final residents = await service.getResidentsByHouseId(widget.houseId);

    if (mounted) {
      setState(() {
        _house = house;
        _residents = residents;
        if (house.latitude != null && house.longitude != null) {
          _gps = (lat: house.latitude!, lng: house.longitude!);
        }
        _loading = false;
      });
    }
  }

  Future<void> _handleGetGPS() async {
    setState(() => _gpsLoading = true);

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('กรุณาอนุญาตการเข้าถึง GPS')),
            );
          }
          setState(() => _gpsLoading = false);
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('กรุณาเปิดสิทธิ์ GPS ในการตั้งค่า')),
          );
        }
        setState(() => _gpsLoading = false);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final newGps = (lat: position.latitude, lng: position.longitude);

      // Save via sync service (offline-first)
      final syncService = ref.read(syncServiceProvider);
      await syncService.saveHouseLocation(
        widget.houseId,
        newGps.lat,
        newGps.lng,
      );

      if (mounted) {
        setState(() {
          _gps = newGps;
          _house = _house?.copyWith(
            latitude: newGps.lat,
            longitude: newGps.lng,
          );
          _gpsLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('ไม่สามารถดึงพิกัดได้: $e')),
        );
        setState(() => _gpsLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: LoadingSpinner(message: 'กำลังโหลดข้อมูล...'),
      );
    }

    final surveyedCount = _residents.where((r) => r.hasRecord).length;
    final progress =
        _residents.isNotEmpty ? surveyedCount / _residents.length : 0.0;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/volunteer'),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('บ้านเลขที่ ${_house?.houseNumber ?? ''}'),
            Text(
              'หมู่ที่ ${_house?.villageNo ?? ''}',
              style: const TextStyle(fontSize: 12, color: AppTheme.slate500),
            ),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() => _loading = true);
          await _loadData();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // House info
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '🏠 ข้อมูลบ้าน',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.slate800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'บ้านเลขที่ ${_house?.houseNumber} หมู่ที่ ${_house?.villageNo}',
                              style: const TextStyle(color: AppTheme.slate600),
                            ),
                            Text(
                              '👥 สมาชิกในบ้าน ${_residents.length} คน',
                              style: const TextStyle(
                                  fontSize: 13, color: AppTheme.slate500),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.amber500, Color(0xFFF97316)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Text('🏡', style: TextStyle(fontSize: 28)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // GPS
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.slate50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '📍 พิกัดบ้าน',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppTheme.slate800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (_gps != null) ...[
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      '✅ บันทึกพิกัดแล้ว',
                                      style: TextStyle(
                                        color: AppTheme.green500,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '${_gps!.lat.toStringAsFixed(6)}, ${_gps!.lng.toStringAsFixed(6)}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.slate500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              OutlinedButton(
                                onPressed: _gpsLoading ? null : _handleGetGPS,
                                child: const Text('🔄 อัปเดต'),
                              ),
                            ],
                          ),
                        ] else
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _gpsLoading ? null : _handleGetGPS,
                              child: _gpsLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('📍 ดึงพิกัดปัจจุบัน (GPS)'),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Progress
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'ความคืบหน้าการสำรวจ',
                        style:
                            TextStyle(fontSize: 13, color: AppTheme.slate600),
                      ),
                      Text(
                        '$surveyedCount/${_residents.length} คน',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.slate800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 10,
                      backgroundColor: AppTheme.slate100,
                      color: AppTheme.teal500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Residents list
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '👥 เลือกบุคคลที่จะสำรวจ',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.slate800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_residents.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(
                        child: Text(
                          'ไม่พบข้อมูลสมาชิกในบ้านนี้',
                          style: TextStyle(color: AppTheme.slate500),
                        ),
                      ),
                    )
                  else
                    ..._residents
                        .map((r) => _ResidentItem(
                              resident: r,
                              houseId: widget.houseId,
                            )),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Age group legend
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📊 กลุ่มอายุ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.slate800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _legendItem(AppTheme.ageGroup05, '0-5 ปี (เด็กเล็ก)'),
                      _legendItem(AppTheme.ageGroup614, '6-14 ปี (วัยเรียน)'),
                      _legendItem(
                          AppTheme.ageGroup1518, '15-18 ปี (วัยรุ่น)'),
                      _legendItem(
                          AppTheme.ageGroup1959, '19-59 ปี (วัยทำงาน)'),
                      _legendItem(
                          AppTheme.ageGroup60, '60+ ปี (ผู้สูงอายุ)'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.slate600)),
      ],
    );
  }
}

class _ResidentItem extends StatelessWidget {
  final ResidentWithAge resident;
  final String houseId;

  const _ResidentItem({required this.resident, required this.houseId});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () =>
            context.push('/survey/${resident.id}?houseId=$houseId'),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.slate50,
            borderRadius: BorderRadius.circular(12),
            border: Border(
              left: BorderSide(
                color: AppTheme.ageGroupColor(resident.ageGroup),
                width: 4,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      resident.fullName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.slate800,
                      ),
                    ),
                  ),
                  resident.hasRecord
                      ? const StatusBadge(
                          text: '✅ สำรวจแล้ว', type: BadgeType.success)
                      : const StatusBadge(
                          text: '⭕ ยังไม่สำรวจ', type: BadgeType.gray),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                resident.relationship,
                style:
                    const TextStyle(fontSize: 13, color: AppTheme.slate500),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    '🎂 อายุ ${resident.age} ปี',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.slate500),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '📅 เกิด ${formatThaiDateShort(resident.birthDate)}',
                    style: const TextStyle(
                        fontSize: 12, color: AppTheme.slate500),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AgeGroupBadge(ageGroup: resident.ageGroup),
                  const Text(
                    'กรอกแบบฟอร์ม →',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppTheme.teal600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
