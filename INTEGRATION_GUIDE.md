# TKNOWAGE Barcode & QR Code Scanner Integration Guide

This guide explains how to copy and paste this barcode/QR code book delivery verification module into your main **TKNOWAGE** Flutter application in **less than 5 minutes**.

---

## Architecture Overview

All code for this feature is cleanly isolated inside a single modular folder:
```
lib/features/book_scanner/
├── tknowage_scanner.dart               <-- Unified public entry-point facade
├── models/
│   ├── scanned_book_order.dart         <-- Order, Copy ID, Customer, and Delivery data model
│   └── scan_result.dart                <-- Raw scan wrapper
├── services/
│   ├── barcode_parser.dart             <-- Decodes TKNW-ORD-20814-123, JSON QR, or URLs
│   └── order_verification_service.dart <-- Interface + Mock & Production API templates
├── screens/
│   ├── order_details_screen.dart       <-- Step 4: Customer Order Details Screen with CTA
│   ├── book_scanner_screen.dart        <-- Step 5: Live Viewfinder Scanner with animated laser & flash
│   ├── verify_order_screen.dart        <-- Step 6: 'Valid Order Found' verification screen
│   └── book_received_screen.dart       <-- Step 7: Celebratory Confetti checkmark screen
├── widgets/
│   ├── scanner_overlay_painter.dart    <-- Custom painter for cutout box & laser beam
│   ├── manual_code_dialog.dart         <-- 'Enter Code Manually' bottom sheet with sample chips
│   └── order_info_card.dart            <-- Book cover thumbnail, metadata row, status pill
└── theme/
    └── scanner_colors.dart             <-- TKNOWAGE dark teal brand color palette
```

---

## Step 1: Copy the Folder

Copy the directory `lib/features/book_scanner/` from this project directly into your main app's `lib/features/` (or `lib/`) directory:

```
<your-main-app>/
  └── lib/
      └── features/
          └── book_scanner/   <--- Paste here
```

---

## Step 2: Add Dependencies to `pubspec.yaml`

In your main app's `pubspec.yaml`, add the following dependencies under `dependencies:`:

```yaml
dependencies:
  flutter:
    sdk: flutter

  # Scanner & UI dependencies:
  mobile_scanner: ^7.4.2
  confetti: ^0.8.0
  intl: ^0.20.3
```

Then run in your terminal:
```bash
flutter pub get
```

---

## Step 3: Platform Permissions

### Android
Open `android/app/src/main/AndroidManifest.xml` and ensure camera permission is declared before `<application>`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Camera permissions for barcode/QR code scanning -->
    <uses-permission android:name="android.permission.CAMERA" />
    <uses-feature android:name="android.hardware.camera" android:required="false" />

    <application
       ...
```

### iOS
Open `ios/Runner/Info.plist` and add the camera usage description inside `<dict>`:

```xml
<key>NSCameraUsageDescription</key>
<string>Camera access is needed to scan book QR codes and barcodes for delivery verification.</string>
```

---

## Step 4: Connect Your Real Backend API

By default, the module uses `MockOrderVerificationService` (seeded with sample books *Percy Jackson* and *Atomic Habits*).

To connect to your real backend, implement `OrderVerificationService` using `http` or `dio`:

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'features/book_scanner/tknowage_scanner.dart';

class MyProductionOrderVerificationService implements OrderVerificationService {
  final String apiBaseUrl;
  final String authToken;

  MyProductionOrderVerificationService({
    required this.apiBaseUrl,
    required this.authToken,
  });

  @override
  Future<ScannedBookOrder?> verifyCode(String rawCode) async {
    final response = await http.post(
      Uri.parse('$apiBaseUrl/api/v1/orders/verify-code'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      },
      body: jsonEncode({'code': rawCode}),
    );

    if (response.statusCode == 200) {
      return ScannedBookOrder.fromJson(jsonDecode(response.body));
    }
    return null;
  }

  @override
  Future<bool> confirmReceiveBook({
    required String orderId,
    required String copyId,
  }) async {
    final response = await http.post(
      Uri.parse('$apiBaseUrl/api/v1/orders/$orderId/confirm-receipt'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $authToken',
      },
      body: jsonEncode({'copyId': copyId}),
    );
    return response.statusCode == 200;
  }

  @override
  Future<ScannedBookOrder?> getOrderById(String orderId) async {
    final response = await http.get(
      Uri.parse('$apiBaseUrl/api/v1/orders/$orderId'),
      headers: {'Authorization': 'Bearer $authToken'},
    );
    if (response.statusCode == 200) {
      return ScannedBookOrder.fromJson(jsonDecode(response.body));
    }
    return null;
  }
}
```

Register it once at app startup:
```dart
void main() {
  TknowageScanner.setVerificationService(
    MyProductionOrderVerificationService(
      apiBaseUrl: 'https://api.tknowage.com',
      authToken: 'USER_JWT_TOKEN',
    ),
  );
  runApp(const MyApp());
}
```

---

## Step 5: Launching the Scanner from Your Main App

### Option A: Open Scanner Directly (1 Line of Code)
Trigger from any button or screen in your app:

```dart
import 'features/book_scanner/tknowage_scanner.dart';

// Inside any onPressed / onTap:
TknowageScanner.openScanner(
  context,
  onOrderConfirmed: (confirmedOrder) {
    print('Order confirmed: ${confirmedOrder.orderId}');
    // Refresh your main app's orders list or update state
  },
);
```

### Option B: Open Full Flow with Customer Order Details (Step 4)
```dart
import 'features/book_scanner/tknowage_scanner.dart';

// If you already have the order data:
TknowageScanner.startReceiveFlow(
  context,
  initialOrder: myScannedBookOrder,
);
```

---

## Barcode & QR Code Formats Supported

The built-in parser automatically handles all of the following without any changes:

1. **Standard TKNOWAGE Barcode**:
   `TKNW-ORD-20814-123` or `TKNW-ORD-20814-TK-000123`
2. **JSON QR Code**:
   ```json
   {"orderId": "ORD-20814", "copyId": "TK-000123"}
   ```
3. **URL QR Code**:
   `https://tknowage.com/verify?orderId=ORD-20814&copyId=TK-000123`
4. **Direct Order / Copy ID**:
   `ORD-20814` or `TK-000123`
