import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server/gmail.dart';

class SosService {

  static Future<void> sendSOS() async {

    try {

      /// 1️⃣ Get GPS location
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      String locationLink =
          "https://maps.google.com/?q=${position.latitude},${position.longitude}";

      String message =
          "🚨 SOS! I need help.\n\nMy Location:\n$locationLink";


      /// 2️⃣ Receiver email (emergency contact)
      List<String> emails = [
        "himalpatel2242@gmail.com"
      ];


      /// 3️⃣ Sender email (the account sending the email)
      const String gmailUser = "pshreyapatel1211@gmail.com";

      /// 4️⃣ Gmail App Password of sender
      const String gmailPassword = "xuovxvshkzaptrab";


      final smtpServer = gmail(gmailUser, gmailPassword);


      final emailMessage = Message()
        ..from = const Address("pshreyapatel1211@gmail.com", "Call4Help SOS")
        ..recipients.addAll(emails)
        ..subject = "🚨 SOS Alert - Call4Help"
        ..text = message
        ..html = "<h2>SOS Alert</h2><p>$message</p>";


      await send(emailMessage, smtpServer);

      print("📧 SOS Email sent successfully");

    } catch (e) {

      print("❌ SOS Email error: $e");

    }
  }
}








// import 'package:geolocator/geolocator.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:mailer/mailer.dart';
// import 'package:mailer/smtp_server/gmail.dart';

// class SosService {

//   static Future<void> sendSOS() async {

//     try {

//       /// Get GPS location
//       Position position = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.high,
//       );

//       String locationLink =
//           "https://maps.google.com/?q=${position.latitude},${position.longitude}";

//       String message =
//           "🚨 SOS! I need help.\n\nMy Location:\n$locationLink";

//       /// Load stored emails
//       SharedPreferences prefs = await SharedPreferences.getInstance();

//       List<String> emails =
//           prefs.getStringList("emergency_emails") ?? ["pshreyapatel1211@gmail.com"];

//       /// Gmail account sending the alert
//       const String gmailUser = "pshreyapatel1211@gmail.com";

//       /// ⚠️ Replace with Gmail App Password
//       const String gmailPassword = "xuovxvshkzap";

//       final smtpServer = gmail(gmailUser, gmailPassword);

//       final emailMessage = Message()
//         ..from = const Address(gmailUser, "Call4Help SOS")
//         ..recipients.addAll(emails)
//         ..subject = "🚨 SOS Alert - Call4Help"
//         ..text = message
//         ..html = "<h2>SOS Alert</h2><p>$message</p>";

//       await send(emailMessage, smtpServer);

//       print("📧 SOS Email sent successfully");

//     } catch (e) {

//       print("❌ SOS Email error: $e");

//     }
//   }
// }