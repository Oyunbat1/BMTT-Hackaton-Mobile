# HeyBro! mobile (Flutter + GetX, LaS-Vegas)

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

## Push notifications (Android only)

iOS push needs an Apple developer account, so push is Android only for now. Staff phones subscribe to
one Firebase topic for their inbox (`school_<id>`, `beg_<id>`, `ministry`). When a student sends a
report, or a report is moved up a level, the backend pushes to that inbox's topic. There is no
device-token table. The push never contains the student's name or the description.

Without the Firebase files the app builds and runs as before, just without push.

### One-time setup

1. [Firebase console](https://console.firebase.google.com) → create a project (Analytics not needed).
2. Add an **Android app** with package name `mn.bmtt.sos_app`. Download `google-services.json` and put it at
   `mobile/android/app/google-services.json`.
3. Project settings → **Service accounts** → *Generate new private key*. This JSON is a secret: never commit it.
4. Vercel → back-end project → Settings → Environment Variables: add `FIREBASE_SERVICE_ACCOUNT`, paste the
   whole JSON as the value, then redeploy. For a local backend put the same line in `back-end/.env.local`.

### Test: student phone → school phone

1. Build the APK (it uses the deployed backend, `env/prod.json`): `./run.sh apk`.
2. Send `build/app/outputs/flutter-apk/app-release.apk` to the tester's Android phone and install it
   (allow "install unknown apps").
3. Tester logs in as `school1` and allows notifications. That subscribes the phone to its school's topic.
4. Tester closes the app or locks the phone.
5. On your device, log in as `student1` (a student of the same school) and hold the SOS button for 5 s.
6. The tester's phone shows "Яаралтай дохио ирлээ". Tapping it opens the report.

If nothing arrives: check the Vercel function logs for `push failed`. Also check that the tester allowed
notifications, and that `student1` and `school1` are in the same school. Some phones (Xiaomi, Huawei,
Oppo) block background apps: set battery to "No restrictions" for HearMe.
