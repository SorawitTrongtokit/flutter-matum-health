# 📱 Healthy Family App (Flutter)

Flutter mobile app สำหรับอาสาสมัครสาธารณสุข (อสม.) — ระบบแบบฟอร์มครอบครัวสุขภาพดี รพ.สต.มะตูม

## Features

- **🔐 Volunteer Login** — เข้าสู่ระบบด้วยเลขบัตรประชาชน + เบอร์โทร
- **🏠 House Management** — ดูรายชื่อบ้านในความรับผิดชอบ, บันทึก GPS
- **📝 Health Survey** — กรอกแบบฟอร์มสุขภาพแยก 5 กลุ่มวัย (0-5, 6-14, 15-18, 19-59, 60+)
- **📊 Dashboard** — สถิติภาพรวม, กราฟ, ตารางรายกลุ่มวัย/รายหมู่บ้าน
- **🗺️ Interactive Map** — แผนที่ OpenStreetMap แสดงตำแหน่งบ้าน + สถานะ
- **📴 Offline Support** — กรอกฟอร์มออฟไลน์ แล้ว sync เมื่อมีเน็ต
- **🔒 PDPA Compliant** — ข้อมูลเก็บอย่างปลอดภัย

## Tech Stack

| Layer | Package |
|---|---|
| State Management | `flutter_riverpod` |
| Routing | `go_router` |
| Backend | `supabase_flutter` (reuse existing Supabase project) |
| Maps | `flutter_map` + OpenStreetMap |
| Charts | `fl_chart` |
| GPS | `geolocator` |
| Offline DB | `drift` (SQLite) |
| Connectivity | `connectivity_plus` |
| Theming | Material 3 + original teal/purple palette |

## Getting Started

### Prerequisites

- Flutter SDK 3.7+
- Dart 3.7+
- Android Studio / Xcode
- Existing Supabase project (same as the Next.js web app)

### Setup

1. **Generate platform files** (if not yet created):
   ```bash
   cd healthy_family_app
   flutter create . --platforms android,ios
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Generate drift database code**:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. **Run with Supabase config**:
   ```bash
   flutter run \
     --dart-define=SUPABASE_URL=https://your-project.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=your-anon-key
   ```

### Environment Variables

Pass via `--dart-define` at build time:

| Variable | Description |
|---|---|
| `SUPABASE_URL` | Supabase project URL |
| `SUPABASE_ANON_KEY` | Supabase anon/public key |

### Supabase Edge Function

Deploy the `volunteer-login` Edge Function to handle rate-limited volunteer authentication:

```bash
cd supabase/functions/volunteer-login
supabase functions deploy volunteer-login
```

### Required: `rate_limits` Table

The Edge Function uses a `rate_limits` table for login rate limiting. Create it in Supabase SQL Editor:

```sql
CREATE TABLE IF NOT EXISTS rate_limits (
  key TEXT PRIMARY KEY,
  attempts INT DEFAULT 0,
  locked_until TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Allow service role full access
ALTER TABLE rate_limits ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Service role can manage rate_limits"
  ON rate_limits FOR ALL
  USING (auth.role() = 'service_role');
```

## Project Structure

```
lib/
├── main.dart                   # Entry point
├── app.dart                    # MaterialApp + GoRouter + Theme
├── config/                     # Supabase config
├── models/                     # Data models (Volunteer, House, Resident, HealthRecord)
├── services/                   # Auth, Supabase queries, Sync logic
├── providers/                  # Riverpod state providers
├── database/                   # drift (SQLite) offline DB
├── utils/                      # Calculations, validation, Thai date
├── screens/                    # All UI screens
│   ├── login/
│   ├── volunteer/
│   ├── survey/
│   ├── dashboard/
│   ├── map/
│   └── privacy/
├── widgets/                    # Reusable UI widgets
├── theme/                      # Material 3 theme
└── router/                     # GoRouter config
```

## Building for Release

### Android
```bash
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

### iOS
```bash
flutter build ios --release \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

## Admin Panel

Admin panel ยังคงใช้ Next.js web app เดิม — ไม่ได้ migrate มา mobile
