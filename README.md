# BijliSmart (Firebase edition)

## Setup
1. Install the Flutter SDK and Android Studio. In Android Studio add the **Flutter** plugin,
   and under SDK Manager > SDK Tools tick **Android SDK Command-line Tools**.
   Then run `flutter doctor --android-licenses` and `flutter doctor`.
2. In the Firebase console create a project, enable **Authentication > Email/Password**,
   and create a **Firestore** database (production mode).
3. Install Node.js (only needed for the Firebase command-line tool), then:
       npm install -g firebase-tools
       firebase login
       dart pub global activate flutterfire_cli
4. Create the app and copy in this code:
       flutter create --org com.yourname bijlismart
   Replace its `lib` folder with the one here and delete `test/widget_test.dart`.
5. Inside the project:
       flutter pub add firebase_core firebase_auth cloud_firestore flutter_riverpod fl_chart
       flutterfire configure
6. Paste `firestore.rules` into Firestore > Rules and click Publish.
7. Start an emulator in Device Manager (or plug in a phone), then `flutter run`.

## First use
Settings: enter your budget, slabs and charges from a recent bill (no rates are built in).
Then add appliances. Add meter readings on different days to get measured projections.

## Test checklist
- Register, log out, log in, reset password.
- Add, edit, delete an appliance; repeat one in airplane mode and reconnect.
- Save a tariff and check one calculated bill by hand.
- Enter readings (an earlier day can be added in the Firebase console, id YYYY-MM-DD, field value).

## Not included yet
Push notifications (FCM), scheduled reminders, Cloud Functions, Hive, profile editing,
theme switch (follows the phone), weekly chart, custom billing cycle day.
