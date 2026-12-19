# Build APK

Upload seluruh file proyek ke GitHub branch `main`. Buka Actions → Build Android APK → Run workflow. Runner akan membuat Android scaffolding, menjalankan `flutter pub get`, `flutter analyze`, `flutter test`, lalu `flutter build apk --release`.

Unduh artifact `Es-Teh-Teras-Kasir-APK` dan ekstrak `app-release.apk`.

Package ID: `id.esteh.teras.kasir`; minSdk 24. Periksa `android/app/build.gradle.kts` hasil generate sebelum rilis.
