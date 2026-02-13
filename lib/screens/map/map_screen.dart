import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../models/dashboard_stats.dart';
import '../../providers/service_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/loading_spinner.dart';

final _mapDataProvider =
    FutureProvider.autoDispose<List<HouseMapData>>((ref) {
  return ref.watch(supabaseServiceProvider).getHouseMapData();
});

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  bool showGreen = true;
  bool showRed = true;
  bool showYellow = true;
  bool showGray = true;
  bool emergencyMode = false;
  String searchQuery = '';
  HouseMapData? selectedHouse;

  @override
  Widget build(BuildContext context) {
    final mapDataAsync = ref.watch(_mapDataProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('🗺️ แผนที่หลังคาเรือน'),
            Text('แสดงตำแหน่งและสถานะการสำรวจ',
                style: TextStyle(fontSize: 11, color: AppTheme.slate500)),
          ],
        ),
      ),
      body: mapDataAsync.when(
        loading: () => const LoadingSpinner(message: 'กำลังโหลดแผนที่...'),
        error: (e, _) => Center(child: Text('เกิดข้อผิดพลาด: $e')),
        data: (houseData) => _MapBody(
          houseData: houseData,
          showGreen: showGreen,
          showRed: showRed,
          showYellow: showYellow,
          showGray: showGray,
          emergencyMode: emergencyMode,
          searchQuery: searchQuery,
          selectedHouse: selectedHouse,
          onFilterChanged: (g, r, y, gr) => setState(() {
            showGreen = g;
            showRed = r;
            showYellow = y;
            showGray = gr;
          }),
          onEmergencyToggle: () =>
              setState(() => emergencyMode = !emergencyMode),
          onSearchChanged: (q) => setState(() => searchQuery = q),
          onHouseSelected: (h) => setState(() =>
              selectedHouse = selectedHouse?.id == h?.id ? null : h),
        ),
      ),
    );
  }
}

class _MapBody extends StatelessWidget {
  final List<HouseMapData> houseData;
  final bool showGreen, showRed, showYellow, showGray, emergencyMode;
  final String searchQuery;
  final HouseMapData? selectedHouse;
  final void Function(bool g, bool r, bool y, bool gr) onFilterChanged;
  final VoidCallback onEmergencyToggle;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<HouseMapData?> onHouseSelected;

  const _MapBody({
    required this.houseData,
    required this.showGreen,
    required this.showRed,
    required this.showYellow,
    required this.showGray,
    required this.emergencyMode,
    required this.searchQuery,
    required this.selectedHouse,
    required this.onFilterChanged,
    required this.onEmergencyToggle,
    required this.onSearchChanged,
    required this.onHouseSelected,
  });

  Color _markerColor(HouseMapData h) {
    final allSurveyed =
        h.surveyedCount == h.totalResidents && h.totalResidents > 0;
    final anyFailed = h.residents.any((r) => r.status == 'failed');

    if (allSurveyed && !anyFailed) return AppTheme.green500;
    if (anyFailed) return AppTheme.red500;
    if (h.status == 'partial') return AppTheme.amber500;
    return AppTheme.slate400;
  }

  bool _shouldShow(HouseMapData h) {
    if (emergencyMode) {
      return h.residents
          .any((r) => r.dependency == 'has_caregiver' || r.dependency == 'no_caregiver');
    }

    final color = _markerColor(h);
    if (color == AppTheme.green500 && !showGreen) return false;
    if (color == AppTheme.red500 && !showRed) return false;
    if (color == AppTheme.amber500 && !showYellow) return false;
    if (color == AppTheme.slate400 && !showGray) return false;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    // Filter houses with GPS
    final housesWithGps =
        houseData.where((h) => h.latitude != 0 && h.longitude != 0).toList();

    final visibleHouses = housesWithGps.where(_shouldShow).toList();

    // Stats
    final total = houseData.length;
    final complete = houseData.where((h) => h.status == 'complete').length;
    final partial = houseData.where((h) => h.status == 'partial').length;
    final notSurveyed =
        houseData.where((h) => h.status == 'not_surveyed').length;
    final allPassed = houseData
        .where((h) =>
            h.surveyedCount == h.totalResidents &&
            h.totalResidents > 0 &&
            h.residents.every((r) => r.status == 'passed'))
        .length;
    final hasFailed =
        houseData.where((h) => h.residents.any((r) => r.status == 'failed')).length;

    // Map center
    LatLng center;
    if (visibleHouses.isNotEmpty) {
      final avgLat =
          visibleHouses.map((h) => h.latitude).reduce((a, b) => a + b) /
              visibleHouses.length;
      final avgLng =
          visibleHouses.map((h) => h.longitude).reduce((a, b) => a + b) /
              visibleHouses.length;
      center = LatLng(avgLat, avgLng);
    } else {
      center = const LatLng(14.8, 100.6); // default Thailand
    }

    // Search filter
    final filteredHouses = houseData
        .where((h) =>
            h.houseNumber.contains(searchQuery) ||
            h.headOfHouse.contains(searchQuery))
        .toList()
      ..sort((a, b) => a.houseNumber.compareTo(b.houseNumber));

    return ListView(
      children: [
        // Stats summary
        Padding(
          padding: const EdgeInsets.all(16),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('📊 สรุปหลังคาเรือน',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.slate800)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _miniStat('$total', '🏠 ทั้งหมด', AppTheme.teal500),
                    _miniStat('$allPassed', '✅ ผ่านทุกคน', AppTheme.green500),
                    _miniStat('$hasFailed', '🔴 มีคนไม่ผ่าน', AppTheme.red500),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _miniStat('$complete', 'สำรวจครบ', AppTheme.green500),
                    _miniStat('$partial', 'บางส่วน', AppTheme.amber500),
                    _miniStat('$notSurveyed', 'ยังไม่สำรวจ', AppTheme.slate400),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Filter toggles
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppCard(
            child: Column(
              children: [
                const Text('🎯 กรองหมุด (คลิกเพื่อซ่อน/แสดง)',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.slate800)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    _filterChip(
                        'ผ่าน ($allPassed)', AppTheme.green500, showGreen,
                        () => onFilterChanged(!showGreen, showRed, showYellow, showGray)),
                    _filterChip(
                        'ไม่ผ่าน ($hasFailed)', AppTheme.red500, showRed,
                        () => onFilterChanged(showGreen, !showRed, showYellow, showGray)),
                    _filterChip(
                        'บางส่วน ($partial)', AppTheme.amber500, showYellow,
                        () => onFilterChanged(showGreen, showRed, !showYellow, showGray)),
                    _filterChip(
                        'ยังไม่สำรวจ ($notSurveyed)', AppTheme.slate400, showGray,
                        () => onFilterChanged(showGreen, showRed, showYellow, !showGray)),
                  ],
                ),
                const SizedBox(height: 12),
                // Emergency mode
                InkWell(
                  onTap: onEmergencyToggle,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: emergencyMode
                          ? const Color(0xFFFFF7ED)
                          : AppTheme.slate50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: emergencyMode
                            ? const Color(0xFFF97316)
                            : AppTheme.slate200,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '🚨 โหมดฉุกเฉิน - ผู้มีภาวะพึ่งพิง',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: emergencyMode
                                ? const Color(0xFFF97316)
                                : AppTheme.slate600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: emergencyMode
                                ? const Color(0xFFF97316)
                                : AppTheme.slate400,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            emergencyMode ? 'เปิด' : 'ปิด',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Map
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppCard(
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                height: 350,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: center,
                    initialZoom: 14,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.anamai.healthy_family_app',
                    ),
                    MarkerLayer(
                      markers: visibleHouses.map((h) {
                        final color = _markerColor(h);
                        final isSelected = selectedHouse?.id == h.id;
                        return Marker(
                          point: LatLng(h.latitude, h.longitude),
                          width: isSelected ? 36 : 28,
                          height: isSelected ? 36 : 28,
                          child: GestureDetector(
                            onTap: () => onHouseSelected(h),
                            child: Container(
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.slate800
                                      : Colors.white,
                                  width: isSelected ? 3 : 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Selected house popup
        if (selectedHouse != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: _HousePopup(
              house: selectedHouse!,
              onClose: () => onHouseSelected(null),
            ),
          ),

        const SizedBox(height: 8),

        // Search & list
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('🔍 ค้นหาบ้าน',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.slate800)),
                const SizedBox(height: 8),
                TextField(
                  decoration: const InputDecoration(
                    hintText: '🔍 ค้นหาเลขที่บ้าน หรือชื่อเจ้าบ้าน...',
                    isDense: true,
                  ),
                  onChanged: onSearchChanged,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 300,
                  child: ListView.builder(
                    itemCount: filteredHouses.length,
                    itemBuilder: (context, index) {
                      final h = filteredHouses[index];
                      final isSelected = selectedHouse?.id == h.id;
                      return InkWell(
                        onTap: () => onHouseSelected(h),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.slate50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border(
                              left: BorderSide(
                                width: 4,
                                color: _markerColor(h),
                              ),
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppTheme.teal400
                                          .withValues(alpha: 0.3),
                                      blurRadius: 4,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '🏠 บ้านเลขที่ ${h.houseNumber}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.slate800),
                                    ),
                                    Text(
                                      'หมู่ ${h.villageNo} | ${h.headOfHouse} | 👥 ${h.totalResidents} คน',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: AppTheme.slate500),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${h.surveyedCount}/${h.totalResidents}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: AppTheme.slate600),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Text(
                  'แสดง ${filteredHouses.length} จาก ${houseData.length} หลังคาเรือน',
                  style: const TextStyle(
                      fontSize: 12, color: AppTheme.slate500),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _miniStat(String value, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text(label,
              style:
                  const TextStyle(fontSize: 11, color: AppTheme.slate500)),
        ],
      ),
    );
  }

  Widget _filterChip(
      String label, Color color, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? color.withValues(alpha: 0.1) : AppTheme.slate100,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: active ? color : AppTheme.slate200,
            width: active ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: active ? color : AppTheme.slate400,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: active ? color : AppTheme.slate500,
                )),
          ],
        ),
      ),
    );
  }
}

class _HousePopup extends StatelessWidget {
  final HouseMapData house;
  final VoidCallback onClose;

  const _HousePopup({required this.house, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      border: Border.all(color: AppTheme.teal400, width: 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('🏠 บ้านเลขที่ ${house.houseNumber}',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.slate800)),
              GestureDetector(
                onTap: onClose,
                child: const Icon(Icons.close, size: 20, color: AppTheme.slate400),
              ),
            ],
          ),
          Text(
            'หมู่ ${house.villageNo} | ${house.headOfHouse}',
            style: const TextStyle(fontSize: 13, color: AppTheme.slate500),
          ),
          const SizedBox(height: 8),
          const Text('👥 สมาชิก:',
              style: TextStyle(
                  fontWeight: FontWeight.w600, color: AppTheme.slate800)),
          const SizedBox(height: 4),
          ...house.residents.map((r) {
            final (bg, fg) = switch (r.status) {
              'passed' => (const Color(0xFFF0FDF4), AppTheme.green500),
              'failed' => (const Color(0xFFFEF2F2), AppTheme.red500),
              'other' => (const Color(0xFFEFF6FF), AppTheme.blue500),
              _ => (AppTheme.slate100, AppTheme.slate600),
            };
            final statusLabel = switch (r.status) {
              'passed' => 'ผ่าน',
              'failed' => 'ไม่ผ่าน',
              'other' => 'อื่นๆ',
              _ => 'ยังไม่กรอก',
            };
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration:
                        BoxDecoration(color: fg, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(r.name,
                        style: const TextStyle(
                            fontSize: 13, color: AppTheme.slate800)),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(statusLabel,
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: fg)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
