import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_providers.dart';
import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/validation.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _nationalIdController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _error;
  bool _loading = false;

  @override
  void dispose() {
    _nationalIdController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    setState(() {
      _error = null;
      _loading = true;
    });

    final nationalId = _nationalIdController.text.trim();
    final phone = _phoneController.text.trim();

    // Validate national ID
    final idValidation = validateThaiNationalId(nationalId);
    if (!idValidation.valid) {
      setState(() {
        _error = idValidation.message;
        _loading = false;
      });
      return;
    }

    // Validate phone
    if (phone.length != 10) {
      setState(() {
        _error = 'กรุณากรอกเบอร์โทรศัพท์ 10 หลัก';
        _loading = false;
      });
      return;
    }

    try {
      await ref.read(authStateProvider.notifier).login(nationalId, phone);

      // Cache data for offline use
      final volunteer = ref.read(authStateProvider).valueOrNull;
      if (volunteer != null) {
        final syncService = ref.read(syncServiceProvider);
        syncService.startListening();
        await syncService.cacheVolunteerData(volunteer.id);
      }

      if (mounted) {
        context.go('/volunteer');
      }
    } on AuthException catch (e) {
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'เกิดข้อผิดพลาดในการเชื่อมต่อ';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final nationalId = _nationalIdController.text;
    final phone = _phoneController.text;
    final canSubmit =
        nationalId.length == 13 && phone.length == 10 && !_loading;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.local_hospital,
                    size: 48,
                    color: AppTheme.teal600,
                  ),
                ),
                const SizedBox(height: 16),

                // Title
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [AppTheme.teal600, AppTheme.purple600],
                  ).createShader(bounds),
                  child: const Text(
                    'ระบบแบบฟอร์มครอบครัวสุขภาพดี',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'รพ.สต.มะตูม | ตำบลมะตูม',
                  style: TextStyle(color: AppTheme.slate500, fontSize: 14),
                ),
                const SizedBox(height: 32),

                // Login card
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        '🔐 เข้าสู่ระบบสำหรับอาสาสมัคร',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.slate800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),

                      // National ID
                      const Text(
                        'เลขบัตรประชาชน 13 หลัก',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.slate800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _nationalIdController,
                        keyboardType: TextInputType.number,
                        maxLength: 13,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          hintText: 'กรอกเลขบัตรประชาชน',
                          counterText: '',
                        ),
                        onChanged: (_) => setState(() => _error = null),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${nationalId.length}/13 หลัก',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.slate400,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Phone
                      const Text(
                        'เบอร์โทรศัพท์ 10 หลัก',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.slate800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        maxLength: 10,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          hintText: '08X-XXX-XXXX',
                          counterText: '',
                        ),
                        onChanged: (_) => setState(() => _error = null),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '${phone.length}/10 หลัก',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.slate400,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Error
                      if (_error != null)
                        Container(
                          padding: const EdgeInsets.all(12),
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: const Color(0xFFFECACA)),
                          ),
                          child: Text(
                            '⚠️ $_error',
                            style: const TextStyle(
                              color: AppTheme.red500,
                              fontSize: 13,
                            ),
                          ),
                        ),

                      // Submit
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: canSubmit ? _handleLogin : null,
                          child: _loading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text('เข้าสู่ระบบ'),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Security notice
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFFBFDBFE)),
                        ),
                        child: const Text(
                          '🔒 เพื่อความปลอดภัย กรุณากรอกเบอร์โทรศัพท์ที่ลงทะเบียนไว้',
                          style: TextStyle(fontSize: 12, color: AppTheme.blue500),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  '© 2024 รพ.สต.มะตูม | ระบบบันทึกข้อมูลสุขภาพประชาชน',
                  style: TextStyle(fontSize: 12, color: AppTheme.slate400),
                ),
                TextButton(
                  onPressed: () => context.push('/privacy'),
                  child: const Text(
                    '🔐 นโยบายความเป็นส่วนตัว',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
