import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/resident.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_providers.dart';
import '../../theme/app_theme.dart';
import '../../utils/calculations.dart';
import '../../utils/thai_date.dart';
import '../../utils/validation.dart';
import '../../widgets/app_card.dart';
import '../../widgets/age_group_badge.dart';
import '../../widgets/loading_spinner.dart';

class SurveyScreen extends ConsumerStatefulWidget {
  final String residentId;
  final String houseId;

  const SurveyScreen({
    super.key,
    required this.residentId,
    required this.houseId,
  });

  @override
  ConsumerState<SurveyScreen> createState() => _SurveyScreenState();
}

class _SurveyScreenState extends ConsumerState<SurveyScreen> {
  Resident? _resident;
  bool _loading = true;
  bool _saving = false;
  bool _success = false;
  bool _pdpaConsent = false;

  int _age = 0;
  int _ageMonths = 0;
  String _ageGroup = '19-59';

  // Form data as map for flexibility
  final Map<String, dynamic> _formData = {};
  String? _weightError;
  String? _heightError;

  final _weightController = TextEditingController();
  final _heightController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final volunteer = ref.read(authStateProvider).valueOrNull;
    if (volunteer == null) {
      if (mounted) context.go('/login');
      return;
    }

    final service = ref.read(supabaseServiceProvider);
    final resident = await service.getResidentById(widget.residentId);
    if (resident == null) {
      if (mounted) context.go('/volunteer');
      return;
    }

    final age = calculateAge(resident.birthDate);
    final ageMonths = calculateAgeInMonths(resident.birthDate);
    final ageGroup = getAgeGroup(age);

    // Load existing record
    final existing = await service.getHealthRecord(widget.residentId);

    if (mounted) {
      setState(() {
        _resident = resident;
        _age = age;
        _ageMonths = ageMonths;
        _ageGroup = ageGroup;

        if (existing != null) {
          _formData.addAll(existing.toJson());
          final w = (_formData['weight'] as num?);
          final h = (_formData['height'] as num?);
          if (w != null && w != 0) _weightController.text = '$w';
          if (h != null && h != 0) _heightController.text = '$h';
        } else {
          _formData['resident_id'] = widget.residentId;
          _formData['house_id'] = widget.houseId;
          _formData['age_group'] = ageGroup;
          _formData['record_date'] =
              DateTime.now().toIso8601String().split('T')[0];
        }
        _loading = false;
      });
    }
  }

  void _onFieldChanged(String field, dynamic value) {
    // Validate weight/height
    if (field == 'weight' && value is double) {
      final v = validateWeight(value);
      setState(() => _weightError = v.valid ? null : v.message);
    }
    if (field == 'height' && value is double) {
      final v = validateHeight(value);
      setState(() => _heightError = v.valid ? null : v.message);
    }

    setState(() {
      _formData[field] = value;

      // Auto-calculate criteria
      final w = (_formData['weight'] as num?)?.toDouble();
      final h = (_formData['height'] as num?)?.toDouble();
      if (w != null && w > 0 && h != null && h > 0) {
        _formData['bmi'] = calculateBMI(w, h);

        if (_ageGroup == '0-5' || _ageGroup == '6-14' || _ageGroup == '15-18') {
          final gender = _resident?.gender ?? 'male';
          _formData['weight_criteria'] = getWeightCriteria(w, _ageMonths, gender);
          _formData['height_criteria'] = getHeightCriteria(h, _ageMonths, gender);
          _formData['weight_for_height'] =
              getWeightForHeightCriteria(w, h, gender, _ageMonths);
        }
      }
    });
  }

  bool _isFormComplete() {
    final w = _formData['weight'];
    final h = _formData['height'];
    if (w == null || h == null || w == 0 || h == 0) return false;

    switch (_ageGroup) {
      case '0-5':
        return _formData['vaccination'] != null &&
            _formData['development'] != null &&
            _formData['iron_supplement'] != null;
      case '6-14':
        return _formData['vaccination'] != null &&
            _formData['development'] != null &&
            _formData['oral_health'] != null;
      case '15-18':
        return _formData['alcohol'] != null &&
            _formData['smoking'] != null &&
            _formData['drug_use'] != null;
      case '19-59':
      case '60+':
        return _formData['diabetes'] != null &&
            _formData['hypertension'] != null &&
            _formData['dependency'] != null;
      default:
        return false;
    }
  }

  bool _canSubmit() {
    final hasErrors = _weightError != null || _heightError != null;
    return _pdpaConsent && _isFormComplete() && !hasErrors;
  }

  Future<void> _handleSubmit() async {
    setState(() => _saving = true);

    final recordId =
        _formData['id'] as String? ?? 'hr_${DateTime.now().millisecondsSinceEpoch}';

    final recordJson = <String, dynamic>{
      ..._formData,
      'id': recordId,
      'resident_id': widget.residentId,
      'house_id': widget.houseId,
      'record_date': DateTime.now().toIso8601String().split('T')[0],
      'age_group': _ageGroup,
      'passed_criteria': checkPassedCriteria(_ageGroup, _formData),
    };

    // Save via sync service (offline-first)
    final syncService = ref.read(syncServiceProvider);
    await syncService.saveHealthRecord(recordJson);

    setState(() {
      _saving = false;
      _success = true;
    });

    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      context.go('/volunteer/house/${widget.houseId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
          body: LoadingSpinner(message: 'กำลังโหลดข้อมูล...'));
    }

    if (_success) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('✅', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              const Text(
                'บันทึกข้อมูลสำเร็จ!',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.slate800),
              ),
              const SizedBox(height: 4),
              const Text('กำลังกลับไปหน้าบ้าน...',
                  style: TextStyle(color: AppTheme.slate500)),
            ],
          ),
        ),
      );
    }

    final bmi = (_formData['bmi'] as num?)?.toDouble();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/volunteer/house/${widget.houseId}'),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('แบบฟอร์มสำรวจสุขภาพ'),
            Text(
              getAgeGroupLabel(_ageGroup),
              style: const TextStyle(fontSize: 12, color: AppTheme.slate500),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Person info
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('👤 ข้อมูลผู้ถูกสำรวจ',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: AppTheme.slate800)),
                const SizedBox(height: 4),
                Text(
                  _resident?.fullName ?? '',
                  style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.slate800),
                ),
                Text(
                  'อายุ $_age ปี | เกิด ${formatThaiDate(_resident?.birthDate ?? '')}',
                  style:
                      const TextStyle(fontSize: 13, color: AppTheme.slate500),
                ),
                const SizedBox(height: 6),
                AgeGroupBadge(ageGroup: _ageGroup),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Health form
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('📋 แบบฟอร์มสุขภาพ',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: AppTheme.slate800)),
                const SizedBox(height: 16),

                // Weight & Height
                Row(
                  children: [
                    Expanded(
                      child: _buildNumberField(
                        label: 'น้ำหนัก (กก.)',
                        controller: _weightController,
                        error: _weightError,
                        onChanged: (v) => _onFieldChanged('weight', v),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildNumberField(
                        label: 'ส่วนสูง (ซม.)',
                        controller: _heightController,
                        error: _heightError,
                        onChanged: (v) => _onFieldChanged('height', v),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // BMI
                if (bmi != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: Text(
                      '📊 BMI: ${bmi.toStringAsFixed(1)} ${bmi < 18.5 ? '(ผอม)' : bmi < 25 ? '(ปกติ)' : bmi < 30 ? '(น้ำหนักเกิน)' : '(อ้วน)'}',
                      style: const TextStyle(
                          color: AppTheme.blue500, fontWeight: FontWeight.w600),
                    ),
                  ),

                // Auto-calculated criteria (for 0-18)
                if ((_ageGroup == '0-5' || _ageGroup == '6-14' || _ageGroup == '15-18') &&
                    _formData['weight_criteria'] != null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                          child: _criteriaChip(
                              'น้ำหนัก',
                              CriteriaLabels.weightCriteria[
                                      _formData['weight_criteria']] ??
                                  '',
                              _formData['weight_criteria'] == 'normal')),
                      const SizedBox(width: 6),
                      Expanded(
                          child: _criteriaChip(
                              'ส่วนสูง',
                              CriteriaLabels.heightCriteria[
                                      _formData['height_criteria']] ??
                                  '',
                              _formData['height_criteria'] == 'normal')),
                      const SizedBox(width: 6),
                      Expanded(
                          child: _criteriaChip(
                              'น้ำหนัก/สูง',
                              CriteriaLabels.weightForHeight[
                                      _formData['weight_for_height']] ??
                                  '',
                              _formData['weight_for_height'] == 'normal')),
                    ],
                  ),
                ],
                const SizedBox(height: 16),

                // Age-group specific fields
                ..._buildAgeGroupFields(),

                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),

                // PDPA consent
                CheckboxListTile(
                  value: _pdpaConsent,
                  onChanged: (v) => setState(() => _pdpaConsent = v ?? false),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'ยินยอมให้บันทึกข้อมูลสุขภาพตาม พ.ร.บ.คุ้มครองข้อมูลส่วนบุคคล (PDPA)',
                    style: TextStyle(fontSize: 13, color: AppTheme.slate600),
                  ),
                ),
                const SizedBox(height: 12),

                // Submit
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _canSubmit() && !_saving ? _handleSubmit : null,
                    child: _saving
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('💾 บันทึกข้อมูล'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildNumberField({
    required String label,
    required TextEditingController controller,
    String? error,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: AppTheme.slate800)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
          ],
          decoration: InputDecoration(
            hintText: 'กรอก$label',
            errorText: error,
            isDense: true,
          ),
          onChanged: (v) => onChanged(double.tryParse(v) ?? 0),
        ),
      ],
    );
  }

  Widget _criteriaChip(String label, String value, bool isNormal) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isNormal ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isNormal ? AppTheme.green500 : AppTheme.red500,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(fontSize: 11, color: AppTheme.slate500)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isNormal ? AppTheme.green500 : AppTheme.red500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  List<Widget> _buildAgeGroupFields() {
    switch (_ageGroup) {
      case '0-5':
        return [
          _buildRadioGroup('vaccination', 'การรับวัคซีน',
              CriteriaLabels.vaccination),
          _buildRadioGroup('development', 'พัฒนาการตามวัย',
              CriteriaLabels.development),
          _buildRadioGroup('iron_supplement', 'ยาน้ำเสริมธาตุเหล็ก',
              CriteriaLabels.ironSupplement),
        ];
      case '6-14':
        return [
          _buildRadioGroup('vaccination', 'การรับวัคซีน',
              CriteriaLabels.vaccination),
          _buildRadioGroup('development', 'พัฒนาการตามวัย',
              CriteriaLabels.development),
          _buildRadioGroup('oral_health', 'สุขภาพช่องปาก',
              CriteriaLabels.oralHealth),
        ];
      case '15-18':
        return [
          _buildRadioGroup(
              'alcohol', 'การดื่มสุรา', CriteriaLabels.alcohol),
          _buildRadioGroup(
              'smoking', 'การสูบบุหรี่', CriteriaLabels.smoking),
          _buildRadioGroup(
              'drug_use', 'ประวัติสารเสพติด', CriteriaLabels.drugUse),
        ];
      case '19-59':
      case '60+':
        return [
          _buildRadioGroup(
              'diabetes', 'ผู้ป่วยเบาหวาน', CriteriaLabels.diabetes),
          _buildRadioGroup('hypertension', 'ความดันโลหิตสูง',
              CriteriaLabels.hypertension),
          _buildRadioGroup(
              'dependency', 'ภาวะพึ่งพิง', CriteriaLabels.dependency),
        ];
      default:
        return [];
    }
  }

  Widget _buildRadioGroup(
    String field,
    String label,
    Map<String, String> options,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppTheme.slate800)),
          const SizedBox(height: 8),
          ...options.entries.map((entry) {
            final isSelected = _formData[field] == entry.key;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: InkWell(
                onTap: () => _onFieldChanged(field, entry.key),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.teal500.withValues(alpha: 0.08)
                        : AppTheme.slate50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? AppTheme.teal500 : AppTheme.slate200,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        size: 20,
                        color: isSelected ? AppTheme.teal500 : AppTheme.slate400,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: TextStyle(
                            fontSize: 14,
                            color: isSelected
                                ? AppTheme.teal600
                                : AppTheme.slate600,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
