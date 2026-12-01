import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Android emulators reach the host machine through 10.0.2.2. For a physical
/// phone, replace that address with this PC's LAN IP.
final String baseUrl =
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2/babies_heaven_api'
        : 'http://localhost/babies_heaven_api';

// Shop details shown on the dashboard (edit to your real details)
const String shopName = 'Babies Heaven Shop';
const String shopPhone = '+254 700 000 000';
const String shopEmail = 'info@babiesheaven.co.ke';
const String shopLocation = 'Athi River, Machakos County, Kenya';

// Colours taken from the logo
class AppColors {
  static const pink = Color(0xFFF47FA6);
  static const softPink = Color(0xFFF8B4CE);
  static const paleePink = Color(0xFFFFEAF1);
  static const blue = Color(0xFF5BB5EB);
  static const softBlue = Color(0xFFCFE8FA);
  static const lavender = Color(0xFF9B8FD3);
  static const yellow = Color(0xFFFFD25A);
  static const mint = Color(0xFFBFE8D3);
  static const text = Color(0xFF4A4468);
}
