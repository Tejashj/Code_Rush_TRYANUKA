# MedMesh Deployment & Setup Guide

This guide details how to build and deploy the MedMesh applications (Patient App, Relay Node App, Doctor Dashboard).

---

## 1. Patient & Relay Applications (Android)

Both applications run on standard Android devices (SDK level 21+).

### System Prerequisites
- Flutter SDK installed (>= 3.19.0)
- Android SDK / NDK configured
- Target devices must support Bluetooth Low Energy (BLE 4.2 minimum, BLE 5.0 recommended).

### Permissions Required
Before launch, Android will prompt for the following permissions:
- `BLUETOOTH_SCAN` & `BLUETOOTH_ADVERTISE` & `BLUETOOTH_CONNECT`
- `ACCESS_FINE_LOCATION` (Required by Android to scan BLE devices)
- `POST_NOTIFICATIONS` (For running the background sync service)

### Build Instructions
```bash
# Navigate to the app directory
cd apps/patient_app

# Fetch dependencies
flutter pub get

# Build Release APK
flutter build apk --release
```

---

## 2. Doctor Dashboard (Desktop)

The Doctor Dashboard is built for Windows, Linux, and macOS platforms.

### Building for Windows
```bash
cd apps/doctor_dashboard
flutter pub get
flutter build windows --release
```
The executable will be located in `build\windows\x64\runner\Release\`.

### Building for macOS / Linux
```bash
flutter build macos --release
# or
flutter build linux --release
```
