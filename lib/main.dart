import 'package:flutter/material.dart';
import 'package:voip_app/screens/home_screen.dart';
import 'package:voip_app/screens/voip_service.dart';
import 'package:voip_app/utils/encryption.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}


class MyApp extends StatelessWidget {
  final VoIPService voipService = VoIPService();
  final EncryptionService encryptionService = EncryptionService();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Secure VoIP',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: HomeScreen(
        voipService: voipService,
        encryptionService: encryptionService,
      ),
    );
  }
}