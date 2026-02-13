import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/house.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_providers.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/stat_card.dart';
import '../../widgets/status_badge.dart';
import '../../widgets/loading_spinner.dart';

final _housesProvider =
    FutureProvider.autoDispose<List<HouseWithStats>>((ref) async {
  final volunteer = ref.watch(authStateProvider).valueOrNull;
  if (volunteer == null) return [];
  final service = ref.watch(supabaseServiceProvider);
  return service.getMyHouses(volunteer.id);
});

class VolunteerDashboardScreen extends ConsumerWidget {
  const VolunteerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final volunteer = authState.valueOrNull;
    final housesAsync = ref.watch(_housesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ระบบแบบฟอร์มครอบครัวสุขภาพดี'),
            Text(
              'รพ.สต.มะตูม',
              style: TextStyle(fontSize: 12, color: AppTheme.slate500),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bar_chart_rounded),
            tooltip: 'Dashboard',
            onPressed: () => context.push('/dashboard'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'ออกจากระบบ',
            onPressed: () async {
              final syncService = ref.read(syncServiceProvider);
              syncService.stopListening();
              final db = ref.read(appDatabaseProvider);
              await db.clearAll();
              await ref.read(authStateProvider.notifier).logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: housesAsync.when(
        loading: () => const LoadingSpinner(message: 'กำลังโหลดข้อมูล...'),
        error: (e, _) => Center(child: Text('เกิดข้อผิดพลาด: $e')),
        data: (houses) {
          final totalHouses = houses.length;
          final totalResidents =
              houses.fold<int>(0, (sum, h) => sum + h.totalResidents);
          final totalSurveyed =
              houses.fold<int>(0, (sum, h) => sum + h.surveyedCount);
          final coveragePercent = totalResidents > 0
              ? (totalSurveyed / totalResidents * 100).round()
              : 0;

          return RefreshIndicator(
            onRefresh: () => ref.refresh(_housesProvider.future),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Welcome
                AppCard(
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.teal400, AppTheme.teal600],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child:
                              Text('👤', style: TextStyle(fontSize: 28)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'สวัสดี, ${volunteer?.name ?? ''}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.slate800,
                              ),
                            ),
                            const Text(
                              'อาสาสมัครสาธารณสุขประจำหมู่บ้าน',
                              style: TextStyle(
                                  color: AppTheme.slate500, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Stats grid
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        value: '$totalHouses',
                        label: 'หลังคาเรือน',
                        emoji: '🏠',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: StatCard(
                        value: '$totalResidents',
                        label: 'ประชากร',
                        emoji: '👥',
                        gradient: const LinearGradient(
                          colors: [AppTheme.purple500, AppTheme.pink500],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        value: '$totalSurveyed',
                        label: 'สำรวจแล้ว',
                        emoji: '📝',
                        gradient: const LinearGradient(
                          colors: [AppTheme.blue500, Color(0xFF6366F1)],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: StatCard(
                        value: '$coveragePercent%',
                        label: 'ความคืบหน้า',
                        emoji: '📊',
                        gradient: const LinearGradient(
                          colors: [AppTheme.amber500, Color(0xFFF97316)],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Progress bar
                AppCard(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'ความคืบหน้าการสำรวจ',
                            style: TextStyle(
                                fontSize: 13, color: AppTheme.slate600),
                          ),
                          Text(
                            '$totalSurveyed/$totalResidents คน',
                            style: const TextStyle(
                                fontSize: 13, color: AppTheme.slate600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: totalResidents > 0
                              ? totalSurveyed / totalResidents
                              : 0,
                          minHeight: 12,
                          backgroundColor: AppTheme.slate100,
                          color: AppTheme.teal500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Houses list
                AppCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '🏘️ บ้านในความรับผิดชอบ',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.slate800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (houses.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: Text(
                              'ไม่พบข้อมูลบ้านในความรับผิดชอบ',
                              style: TextStyle(color: AppTheme.slate500),
                            ),
                          ),
                        )
                      else
                        ...houses.map((house) => _HouseListItem(house: house)),
                    ],
                  ),
                ),
                // Sync status
                FutureBuilder<int>(
                  future: ref.read(appDatabaseProvider).getPendingSyncCount(),
                  builder: (context, snap) {
                    final count = snap.data ?? 0;
                    if (count == 0) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: AppCard(
                        color: const Color(0xFFFEF3C7),
                        child: Row(
                          children: [
                            const Icon(Icons.cloud_off,
                                color: AppTheme.amber500),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'มีข้อมูลรอ sync $count รายการ',
                                style: const TextStyle(
                                  color: Color(0xFF92400E),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () async {
                                final syncService =
                                    ref.read(syncServiceProvider);
                                final synced =
                                    await syncService.syncPendingRecords();
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content:
                                            Text('Sync สำเร็จ $synced รายการ')),
                                  );
                                }
                              },
                              child: const Text('Sync'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/map'),
        icon: const Icon(Icons.map_outlined),
        label: const Text('แผนที่'),
        backgroundColor: AppTheme.teal600,
        foregroundColor: Colors.white,
      ),
    );
  }
}

class _HouseListItem extends StatelessWidget {
  final HouseWithStats house;

  const _HouseListItem({required this.house});

  @override
  Widget build(BuildContext context) {
    final badge = _getStatusBadge();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => context.push('/volunteer/house/${house.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppTheme.slate50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '🏠 บ้านเลขที่ ${house.houseNumber}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.slate800,
                      ),
                    ),
                  ),
                  badge,
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'หมู่ ${house.villageNo} | 👥 ${house.totalResidents} คน | 📝 สำรวจแล้ว ${house.surveyedCount} คน',
                style:
                    const TextStyle(fontSize: 13, color: AppTheme.slate500),
              ),
              if (house.failedCount > 0) ...[
                const SizedBox(height: 4),
                Text(
                  '❌ ไม่ผ่าน ${house.failedCount} คน',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.red500,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 4),
              const Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'ดูรายละเอียด →',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.teal600,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  StatusBadge _getStatusBadge() {
    if (house.surveyedCount == 0) {
      return const StatusBadge(text: '⭕ ยังไม่สำรวจ', type: BadgeType.gray);
    } else if (house.surveyedCount < house.totalResidents) {
      return const StatusBadge(
          text: '🟡 สำรวจบางส่วน', type: BadgeType.warning);
    } else if (house.failedCount == 0) {
      return const StatusBadge(
          text: '✅ ผ่านเกณฑ์ทุกคน', type: BadgeType.success);
    } else {
      return const StatusBadge(
          text: '❌ ไม่ผ่านเกณฑ์', type: BadgeType.danger);
    }
  }
}
