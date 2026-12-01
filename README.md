# SOS mobile (Flutter + GetX, LaS-Vegas)

One app for every role: students land on the SOS home; school / BEG / Ministry staff land on the inbox.
Flutter web is the staff dashboard for the demo.

## Run

```bash
fvm flutter run --dart-define=API_URL=http://localhost:3100            # iOS simulator / web
fvm flutter run --dart-define=API_URL=http://10.0.2.2:3100             # Android emulator
fvm flutter build web --dart-define=API_URL=https://<api>.vercel.app   # staff web build
```

Demo accounts (after the DBA runs `back-end/db/seed.sql`): `student1`, `school1`, `beg1`, `ministry1`; password `demo1234`.

## Layout

```
lib/
  main.dart                 registers ApiClient + AuthService, GetMaterialApp
  app/
    config/app_config.dart  API_URL, 108 / 102 numbers
    routes/                 Routes (+ homeFor(user)), AppPages
    service/                ApiClient (Dio, Bearer token, ApiException), AuthService (login, saved session, 401 → login)
    model/                  AppUser, Report (+ Mongolian labels)
    theme/app_theme.dart    placeholder colors until the UI export arrives
    widget/                 EmergencyCallBar, ReportCard, StatusChip
  pages/<feature>/          LaS-Vegas module
    logic/   GetxController: calls services, updates state
    state/   Rx fields only
    view/    widgets only, reads state via Obx
    suite/   Binding + <Feature>Pages (navigation helpers)
```

Features so far: `splash`, `auth` (login), `student_home`, `staff_inbox`.
Next: `sos_create`, `report_detail` (+ chat), `staff_report_detail`, `dashboard`.
