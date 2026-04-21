import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';

class DeviceService {
  static Future<Map<String, String>> getDeviceDetails() async {
    final deviceInfo = DeviceInfoPlugin();

    try {
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;

        return {
          "deviceId": androidInfo.id,
          "model": androidInfo.model,
          "brand": androidInfo.brand,
          "androidVersion": androidInfo.version.release,
        };
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        return {
          "deviceId": iosInfo.identifierForVendor ?? "Unknown",
          "model": iosInfo.utsname.machine,
          "brand": "Apple",
          "iosVersion": iosInfo.systemVersion,
        };
      }
    } catch (_) {
      
      return {"deviceId": "Unknown", "model": "Unknown", "brand": "Unknown"};
    }

    
    return {};
  }
}
