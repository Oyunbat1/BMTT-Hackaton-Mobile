# HearMe mobile (Flutter + GetX, LaS-Vegas)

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
    theme/app_theme.dart    colors from the HearMe prototype (Google AI Studio)
    widget/                 HearMe art (logo, mascots, waves), header, action card, nav bar, emergency button
  pages/<feature>/          LaS-Vegas module
    logic/   GetxController: calls services, updates state
    state/   Rx fields only
    view/    widgets only, reads state via Obx
    suite/   Binding + <Feature>Pages (navigation helpers)
```

Features so far: `splash`, `auth`, `student_home` (tabs), `staff_home` (school), `settings`, `management`.
BEG and Ministry share `management`; the server decides which reports each receives. Its numbers are computed from
`GET /reports` (max 200) until a `/stats` endpoint exists. Groups under 3 are hidden in the recurring-issues summary.
Not built yet: help request, complaint, my requests, report detail, notifications, dark mode.

**Emergency button:** sending an alert is NOT connected. After the 5-second hold the app says nothing was sent and
offers 108 / 102. Keep that message until a real alert exists.

Demo login buttons use the seeded accounts; build with `--dart-define=DEMO_LOGIN=false` to hide them.
