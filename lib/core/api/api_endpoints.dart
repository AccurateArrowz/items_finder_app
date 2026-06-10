import 'dart:io';
import 'package:flutter/foundation.dart';

class ApiEndpoints {
  ApiEndpoints._();

  static const Duration connectionTimeout = Duration(milliseconds: 5000);
  static const Duration receiveTimeout = Duration(milliseconds: 3000);

  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000/api/v1/';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3000/api/v1/';
    }
    return 'http://localhost:3000/api/v1/';
  }

  // Batch Endpoints
  static const String createBatch = 'batch';
  static const String getAllBatch = 'batch';
}
