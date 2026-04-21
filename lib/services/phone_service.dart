
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:mobile_number/mobile_number.dart';

class PhoneService {
  
  static Future<bool> requestSimPermission() async {
    final status = await Permission.phone.request();
    return status.isGranted;
  }

  
  static Future<String> getSimInfo() async {
    if (!kIsWeb && Platform.isAndroid) {
      try {
        
        if (!await requestSimPermission()) {
          return "Permission denied";
        }

        
        List<SimCard>? simCards = await MobileNumber.getSimCards;

        if (simCards != null && simCards.isNotEmpty) {
          List<String> sims = simCards.map((sim) {
            return sim.carrierName ?? sim.displayName ?? "Unknown Network";
          }).toList();

          return sims.join(", "); 
        }

        
        String? number = await MobileNumber.mobileNumber;
        if (number != null && number.isNotEmpty) {
          return "Number: $number";
        }
        final info = await MobileNumber.getSimCards;
        if (info != null) {
          return "Network available";
        }

        return "Unknown SIM";
      } catch (e) {
        debugPrint("SIM error: $e");
        return "Unknown SIM";
      }
    } else {
      return "Unsupported device";
    }
  }
}
