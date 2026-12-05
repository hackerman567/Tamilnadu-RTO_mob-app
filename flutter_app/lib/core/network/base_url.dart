import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class BaseUrl {
  static String get url {
    final env = dotenv.env['ENVIRONMENT'] ?? 'dev';
    
    if (env == 'prod') {
      return dotenv.env['BASE_URL_PROD'] ?? 'https://api.tnrto.gov.in';
    }
    
    // Dev environment
    final devUrl = dotenv.env['BASE_URL_DEV'];
    if (devUrl != null && !kIsWeb && !Platform.isAndroid) return devUrl;

    if (kIsWeb) {
      return 'http://localhost:8000';
    }
    
    try {
      if (Platform.isAndroid) {
        // If BASE_URL_DEV is set, use it (for physical phones)
        // Otherwise default to emulator IP
        return devUrl ?? 'http://10.0.2.2:8000';
      }
    } catch (_) {}
    
    return 'http://localhost:8000';
  }
}
