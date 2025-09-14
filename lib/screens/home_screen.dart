import 'package:flutter/material.dart';
import 'package:voip_app/services/voip_service.dart';
import 'package:voip_app/utils/encryption.dart';
import 'package:voip_app/widgets/call_screen.dart';
import 'package:voip_app/widgets/contact_list.dart';

class HomeScreen extends StatefulWidget {
  final VoIPService voipService;
  final EncryptionService encryptionService;

  const HomeScreen({
    Key? key,
    required this.voipService,
    required this.encryptionService,
  }) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    widget.voipService.initialize();
  }

  @override
  void dispose() {
    widget.voipService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Secure VoIP'),
        backgroundColor: Colors.blue[800],
        elevation: 0,
      ),
      body: StreamBuilder<CallState>(
        stream: widget.voipService.callStateStream,
        builder: (context, snapshot) {
          final callState = snapshot.data ?? CallState.idle;
          
          if (callState == CallState.inCall) {
            return CallScreen(voipService: widget.voipService);
          } else {
            return ContactList(voipService: widget.voipService);
          }
        },
      ),
    );
  }
}
