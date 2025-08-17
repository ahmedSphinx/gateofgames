import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class Constarcts {
  // This class contains constants used throughout the application.
  static const String paymobApiKey =
      'ZXlKaGJHY2lPaUpJVXpVeE1pSXNJblI1Y0NJNklrcFhWQ0o5LmV5SmpiR0Z6Y3lJNklrMWxjbU5vWVc1MElpd2ljSEp2Wm1sc1pWOXdheUk2TWpFME1qWTJMQ0p1WVcxbElqb2lNVGMxTXpFd016RTFNeTR3TVRFeE5EUWlmUS5Pa0xSdUJiX1VLN1dHYlg3MkVTeUFXUDFnUVplbTdzSFlfZGZxRW9fa0RJQTQ5aUpGV2dXM1RzME5SSjIwek1WOXJLNVVIZHAtX0JaS2N6TU1UN0s1UQ==';
  static const String paymobIntegrationId = '2269200';
  static const String paymobWalletIntegrationId = '5199123';
  static const String paymobIframeId = '405919';
  static const String appName = 'Gate of Game';
  static GlobalKey keyBottomNavigationGAMES = GlobalKey();
  static GlobalKey keyBottomCoins = GlobalKey();
  static GlobalKey keyBottominviteCode = GlobalKey();
  static GlobalKey keyBottomdailyGifts = GlobalKey();
  static GlobalKey keyBottomNavigationSERVICES = GlobalKey();
  static GlobalKey keyBottomNavigationFAVORITES = GlobalKey();
  static GlobalKey keyBottomNavigationPROFILE = GlobalKey();
  static void myLoggingF( message) {
    if (kDebugMode) {
      log('DEBUG LOG: $message'); // Or use debugPrint for better handling of large outputs
    }
  }

  static void myLoggingINS(message) {
    if (kDebugMode) {
      inspect(message); // Or use debugPrint for better handling of large outputs
    }
  }
}
