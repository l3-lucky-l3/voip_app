import 'package:flutter/material.dart';
import 'package:voip_app/services/voip_service.dart';

class CallScreen extends StatelessWidget {
  final VoIPService voipService;

  const CallScreen({Key? key, required this.voipService}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[900],
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 60,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.person,
                size: 50,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              voipService.remoteUserId ?? 'Unknown',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Secure call in progress...',
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FloatingActionButton(
                  onPressed: () {
                    // Mute/unmute
                  },
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.mic_off, color: Colors.blue),
                ),
                const SizedBox(width: 20),
                FloatingActionButton(
                  onPressed: () {
                    voipService.endCall();
                    Navigator.pop(context);
                  },
                  backgroundColor: Colors.red,
                  child: const Icon(Icons.call_end, color: Colors.white),
                ),
                const SizedBox(width: 20),
                FloatingActionButton(
                  onPressed: () {
                    // Speaker
                  },
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.volume_up, color: Colors.blue),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
