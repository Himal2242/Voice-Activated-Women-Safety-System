import 'dart:async';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:porcupine_flutter/porcupine_manager.dart';
import 'package:porcupine_flutter/porcupine_error.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import '../services/sos_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {

  PorcupineManager? _porcupineManager;

  bool _isListening = false;
  bool _isInitialized = false;
  bool _sosTriggered = false;
  bool _sendingSOS = false;

  String _statusMessage = 'Initializing...';
  String _detectionMessage = '';

  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _requestPermissionsAndStart();
  }

  Future<void> _requestPermissionsAndStart() async {

    await [
      Permission.microphone,
      Permission.location,
    ].request();

    final service = FlutterBackgroundService();

    if (!await service.isRunning()) {
      service.startService();
    }

    await _initPorcupine();

    if (_isInitialized) {
      await _porcupineManager?.start();

      setState(() {
        _isListening = true;
        _statusMessage = 'Listening for "help"...';
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _porcupineManager?.stop();
    _porcupineManager?.delete();
    super.dispose();
  }

  Future<void> _initPorcupine() async {

    const String accessKey =
        'Uwm/K4y90wdKveyq/Xj+/lS8GB+M+CF8rhhaZUNcrWHMbLfX/V5OTQ==';

    const String keywordPath = 'assets/help.ppn';

    const double sensitivity = 0.5;

    try {

      _porcupineManager = await PorcupineManager.fromKeywordPaths(
        accessKey,
        [keywordPath],
        _wakeWordCallback,
        sensitivities: [sensitivity],
      );

      setState(() {
        _isInitialized = true;
        _statusMessage = 'Ready to listen';
      });

      print('✅ Porcupine initialized');

    } on PorcupineException catch (e) {

      print('🔥 PorcupineException: ${e.message}');

      setState(() {
        _statusMessage = 'Error: ${e.message}';
      });

    } catch (e) {

      print('🔥 Unexpected error: $e');

      setState(() {
        _statusMessage = 'Error: $e';
      });
    }
  }

  void _wakeWordCallback(int keywordIndex) async {

    if (_sendingSOS) return;

    _sendingSOS = true;

    print('🎤 Wake word detected!');

    setState(() {
      _detectionMessage = '🚨 HELP DETECTED!';
      _sosTriggered = true;
    });

    await SosService.sendSOS();

    await Future.delayed(const Duration(seconds: 8));

    _sendingSOS = false;

    if (mounted) {
      setState(() {
        _detectionMessage = '';
        _sosTriggered = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Container(

        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.pink.shade100,
              Colors.pink.shade400,
            ],
          ),
        ),

        child: Stack(
          children: [

            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  ScaleTransition(
                    scale: _pulseController.drive(
                      CurveTween(curve: Curves.easeInOut),
                    ),
                    child: const Icon(
                      Icons.security,
                      size: 120,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 40),

                  Text(
                    _statusMessage,
                    style: const TextStyle(
                      fontSize: 20,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (_detectionMessage.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        _detectionMessage,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),

            if (_sosTriggered)
              Container(
                color: Colors.red.withOpacity(0.9),
                child: const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [

                      Icon(
                        Icons.warning,
                        size: 100,
                        color: Colors.white,
                      ),

                      SizedBox(height: 20),

                      Text(
                        'HELP SENT!',
                        style: TextStyle(
                          fontSize: 32,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 10),

                      Text(
                        'Emergency contacts notified',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}








// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:porcupine_flutter/porcupine_manager.dart';
// import 'package:porcupine_flutter/porcupine_error.dart';
// import 'package:flutter_background_service/flutter_background_service.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../services/sos_service.dart'; // ✅ import the SOS service

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
//   PorcupineManager? _porcupineManager;
//   bool _isListening = false;
//   bool _isInitialized = false;
//   String _statusMessage = 'Initializing...';
//   String _detectionMessage = '';
//   bool _sosTriggered = false;
//   late AnimationController _pulseController;

//   @override
//   void initState() {
//     super.initState();
//     _pulseController = AnimationController(
//       duration: const Duration(seconds: 2),
//       vsync: this,
//     )..repeat(reverse: true);
//     _requestPermissionsAndStart();
//     // Optional: prefill test contacts (remove after adding UI)
//     _prefillTestContacts();
//   }

//   Future<void> _prefillTestContacts() async {
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     // await prefs.setStringList('emergency_phones', ['+1234567890']); // your test number
//     await prefs.setStringList('emergency_emails', ['himalpatel2242@gmail.com']); // test email
//   }

//   Future<void> _requestPermissionsAndStart() async {
//     await [
//       Permission.microphone,
//       Permission.location,
//       Permission.sms,
//     ].request();

//     final service = FlutterBackgroundService();
//     if (!await service.isRunning()) {
//       service.startService();
//     }

//     await _initPorcupine();
//     if (_isInitialized) {
//       await _porcupineManager?.start();
//       setState(() {
//         _isListening = true;
//         _statusMessage = 'Listening for "help"...';
//       });
//     }
//   }

//   @override
//   void dispose() {
//     _pulseController.dispose();
//     _porcupineManager?.stop();
//     _porcupineManager?.delete();
//     super.dispose();
//   }

//   Future<void> _initPorcupine() async {
//     const String accessKey = 'Uwm/K4y90wdKveyq/Xj+/lS8GB+M+CF8rhhaZUNcrWHMbLfX/V5OTQ==';
//     const String keywordPath = 'assets/help.ppn';
//     const double sensitivity = 0.5;

//     try {
//       _porcupineManager = await PorcupineManager.fromKeywordPaths(
//         accessKey,
//         [keywordPath],
//         _wakeWordCallback,
//         sensitivities: [sensitivity],
//       );
//       setState(() {
//         _isInitialized = true;
//         _statusMessage = 'Ready to listen';
//       });
//       print('✅ Porcupine initialized');
//     } on PorcupineException catch (e) {
//       print('🔥 PorcupineException: ${e.message}');
//       setState(() => _statusMessage = 'Error: ${e.message}');
//     } catch (e) {
//       print('🔥 Unexpected error: $e');
//       setState(() => _statusMessage = 'Error: $e');
//     }
//   }

//   void _wakeWordCallback(int keywordIndex) async {
//     print('🎤 Wake word detected!');
//     setState(() {
//       _detectionMessage = '✅ "help" detected!';
//       _sosTriggered = true;
//     });
//     await SosService.sendSOS(); // ✅ call the service
//     Future.delayed(const Duration(seconds: 5), () {
//       if (mounted) {
//         setState(() {
//           _detectionMessage = '';
//           _sosTriggered = false;
//         });
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             colors: [Colors.pink.shade100, Colors.pink.shade400],
//           ),
//         ),
//         child: Stack(
//           children: [
//             Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   ScaleTransition(
//                     scale: _pulseController.drive(CurveTween(curve: Curves.easeInOut)),
//                     child: Icon(Icons.security, size: 120, color: Colors.white),
//                   ),
//                   const SizedBox(height: 40),
//                   Text(
//                     _statusMessage,
//                     style: const TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.w500),
//                   ),
//                   const SizedBox(height: 20),
//                   if (_detectionMessage.isNotEmpty)
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(30),
//                       ),
//                       child: Text(
//                         _detectionMessage,
//                         style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold),
//                       ),
//                     ),
//                 ],
//               ),
//             ),
//             if (_sosTriggered)
//               Container(
//                 color: Colors.red.withOpacity(0.9),
//                 child: Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: const [
//                       Icon(Icons.warning, size: 100, color: Colors.white),
//                       SizedBox(height: 20),
//                       Text('HELP SENT!', style: TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold)),
//                       SizedBox(height: 10),
//                       Text('Emergency contacts notified', style: TextStyle(fontSize: 18, color: Colors.white70)),
//                     ],
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }







// import 'package:flutter/material.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:porcupine_flutter/porcupine_manager.dart';
// import 'package:porcupine_flutter/porcupine_error.dart';
// import 'package:flutter_background_service/flutter_background_service.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   PorcupineManager? _porcupineManager;
//   bool _isListening = false;
//   bool _isInitialized = false;
//   String _statusMessage = 'Initializing...';
//   String _detectionMessage = '';

//   @override
//   void initState() {
//     super.initState();
//     _autoStart();
//   }

//   Future<void> _autoStart() async {
//     PermissionStatus status = await Permission.microphone.request();
//     if (!status.isGranted) {
//       setState(() => _statusMessage = 'Microphone permission denied');
//       return;
//     }

//     final service = FlutterBackgroundService();
//     if (!await service.isRunning()) {
//       service.startService();
//     }

//     await _initPorcupine();
//     if (_isInitialized) {
//       await _porcupineManager?.start();
//       setState(() {
//         _isListening = true;
//         _statusMessage = 'Listening for "help"...';
//       });
//     }
//   }

//   @override
//   void dispose() {
//     _porcupineManager?.stop();
//     _porcupineManager?.delete();
//     super.dispose();
//   }

//   Future<void> _initPorcupine() async {
//     const String accessKey = 'Uwm/K4y90wdKveyq/Xj+/lS8GB+M+CF8rhhaZUNcrWHMbLfX/V5OTQ==';
//     const String keywordPath = 'assets/help.ppn';
//     const double sensitivity = 0.5;

//     try {
//       _porcupineManager = await PorcupineManager.fromKeywordPaths(
//         accessKey,
//         [keywordPath],
//         _wakeWordCallback,
//         sensitivities: [sensitivity],
//       );
//       setState(() {
//         _isInitialized = true;
//         _statusMessage = 'Ready to listen';
//       });
//       print('✅ Porcupine initialized with custom keyword');
//     } on PorcupineException catch (e) {
//       print('🔥 PorcupineException: ${e.message}');
//       setState(() {
//         _statusMessage = 'Porcupine error: ${e.message}';
//       });
//     } catch (e) {
//       print('🔥 Unexpected error: $e');
//       setState(() {
//         _statusMessage = 'Error: $e';
//       });
//     }
//   }

//   void _wakeWordCallback(int keywordIndex) {
//     print('🎤 Wake word detected!');
//     setState(() {
//       _detectionMessage = '✅ "help" detected!';
//     });
//   }

//   Future<void> _toggleListening() async {
//     if (_isListening) {
//       await _porcupineManager?.stop();
//       setState(() {
//         _isListening = false;
//         _statusMessage = 'Stopped listening';
//         _detectionMessage = '';
//       });
//     } else {
//       if (!_isInitialized) {
//         await _initPorcupine();
//         if (!_isInitialized) return;
//       }
//       await _porcupineManager?.start();
//       setState(() {
//         _isListening = true;
//         _statusMessage = 'Listening for "help"...';
//         _detectionMessage = '';
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Call4Help'),
//         backgroundColor: Colors.pink,
//       ),
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const Text(
//                 'Welcome to Call4Help',
//                 style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 20),
//               const Text(
//                 'Your safety companion',
//                 style: TextStyle(fontSize: 16),
//               ),
//               const SizedBox(height: 40),
//               Text(
//                 _statusMessage,
//                 style: const TextStyle(fontSize: 16, color: Colors.grey),
//               ),
//               const SizedBox(height: 10),
//               if (_detectionMessage.isNotEmpty)
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: Colors.green.shade50,
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: Colors.green.shade200),
//                   ),
//                   child: Text(
//                     _detectionMessage,
//                     style: const TextStyle(
//                       fontSize: 20,
//                       color: Colors.green,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               const SizedBox(height: 40),
//               ElevatedButton(
//                 onPressed: _toggleListening,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.pink,
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(30),
//                   ),
//                 ),
//                 child: Text(
//                   _isListening ? 'Stop Listening' : 'Start Listening',
//                   style: const TextStyle(fontSize: 18),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }