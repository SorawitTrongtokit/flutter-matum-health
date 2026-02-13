import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔐 นโยบายความเป็นส่วนตัว'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'นโยบายความเป็นส่วนตัว (PDPA)',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.slate800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'ระบบแบบฟอร์มครอบครัวสุขภาพดี | รพ.สต.มะตูม',
                  style: TextStyle(fontSize: 13, color: AppTheme.slate500),
                ),
                SizedBox(height: 16),
                _SectionTitle('1. ข้อมูลที่เก็บรวบรวม'),
                _SectionBody(
                  'ระบบเก็บรวบรวมข้อมูลส่วนบุคคลดังนี้:\n'
                  '• ข้อมูลประชากร: ชื่อ-นามสกุล, เลขบัตรประชาชน, วันเกิด, เพศ\n'
                  '• ข้อมูลสุขภาพ: น้ำหนัก, ส่วนสูง, BMI, ผลการสำรวจสุขภาพ\n'
                  '• ข้อมูลที่อยู่: เลขที่บ้าน, หมู่บ้าน, พิกัด GPS\n'
                  '• ข้อมูลอาสาสมัคร: ชื่อ, เบอร์โทรศัพท์, เลขบัตรประชาชน',
                ),
                SizedBox(height: 16),
                _SectionTitle('2. วัตถุประสงค์ของการเก็บข้อมูล'),
                _SectionBody(
                  '• บันทึกและติดตามสุขภาพของประชาชนในพื้นที่\n'
                  '• สนับสนุนการทำงานของอาสาสมัครสาธารณสุข\n'
                  '• วิเคราะห์สถิติสุขภาพชุมชนเพื่อการวางแผน\n'
                  '• รายงานข้อมูลต่อหน่วยงานสาธารณสุข',
                ),
                SizedBox(height: 16),
                _SectionTitle('3. การรักษาความปลอดภัย'),
                _SectionBody(
                  '• ข้อมูลถูกเก็บในฐานข้อมูลที่เข้ารหัส\n'
                  '• เข้าถึงได้เฉพาะผู้ที่ได้รับอนุญาต\n'
                  '• มีระบบยืนยันตัวตนก่อนเข้าใช้งาน\n'
                  '• ข้อมูลบนอุปกรณ์ถูกจัดเก็บอย่างปลอดภัย',
                ),
                SizedBox(height: 16),
                _SectionTitle('4. สิทธิของเจ้าของข้อมูล'),
                _SectionBody(
                  'ท่านมีสิทธิตาม พ.ร.บ.คุ้มครองข้อมูลส่วนบุคคล พ.ศ. 2562:\n'
                  '• สิทธิในการเข้าถึงข้อมูล\n'
                  '• สิทธิในการแก้ไขข้อมูล\n'
                  '• สิทธิในการลบข้อมูล\n'
                  '• สิทธิในการถอนความยินยอม\n\n'
                  'หากต้องการใช้สิทธิ กรุณาติดต่อ รพ.สต.มะตูม',
                ),
                SizedBox(height: 16),
                _SectionTitle('5. การติดต่อ'),
                _SectionBody(
                  'โรงพยาบาลส่งเสริมสุขภาพตำบลมะตูม\n'
                  'ตำบลมะตูม อำเภอพรหมพิราม จังหวัดพิษณุโลก',
                ),
              ],
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppTheme.slate800,
      ),
    );
  }
}

class _SectionBody extends StatelessWidget {
  final String text;
  const _SectionBody(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          color: AppTheme.slate600,
          height: 1.6,
        ),
      ),
    );
  }
}
