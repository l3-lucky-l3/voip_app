import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter_sound/flutter_sound.dart';
import 'package:voip_app/utils/encryption.dart';

enum CallState { idle, calling, ringing, inCall, ended }

class VoIPService {
  late IO.Socket socket;
  late FlutterSoundPlayer player;
  late FlutterSoundRecorder recorder;
  CallState callState = CallState.idle;
  String? currentCallId;
  String? remoteUserId;
  Uint8List? aesKey;
  Uint8List? iv;

  final EncryptionService encryptionService;
  final StreamController<CallState> _callStateController = 
      StreamController<CallState>.broadcast();
  final StreamController<Uint8List> _audioDataController = 
      StreamController<Uint8List>.broadcast();

  VoIPService({required this.encryptionService});

  Future<void> initialize() async {
    await _initializeAudio();
    await _initializeSocket();
  }

  Future<void> _initializeAudio() async {
    player = FlutterSoundPlayer();
    recorder = FlutterSoundRecorder();
    
    await player.openPlayer();
    await recorder.openRecorder();
    
    // Настройка обработки аудиоданных
    recorder.setSubscriptionDuration(const Duration(milliseconds: 50));
  }

  Future<void> _initializeSocket() async {
    socket = IO.io('https://your-signaling-server.com', <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });

    socket.onConnect((_) {
      print('Connected to signaling server');
    });

    socket.onDisconnect((_) {
      print('Disconnected from signaling server');
    });

    socket.on('incoming_call', (data) {
      _handleIncomingCall(data);
    });

    socket.on('call_accepted', (data) {
      _handleCallAccepted(data);
    });

    socket.on('call_ended', (data) {
      _handleCallEnded(data);
    });

    socket.on('audio_data', (data) {
      _handleAudioData(data);
    });

    socket.connect();
  }

  Future<void> startCall(String remoteUserId) async {
    this.remoteUserId = remoteUserId;
    callState = CallState.calling;
    _callStateController.add(callState);

    // Генерация ключей шифрования
    aesKey = encryptionService.generateAESKey();
    iv = encryptionService.generateIV();

    // Отправка запроса на звонок
    socket.emit('start_call', {
      'to': remoteUserId,
      'callId': currentCallId,
      'aesKey': encryptionService.encodeBase64(aesKey!),
      'iv': encryptionService.encodeBase64(iv!),
    });

    // Начало записи и передачи аудио
    await _startAudioStream();
  }

  Future<void> acceptCall() async {
    callState = CallState.inCall;
    _callStateController.add(callState);
    
    socket.emit('accept_call', {
      'callId': currentCallId,
    });

    await _startAudioStream();
  }

  Future<void> endCall() async {
    socket.emit('end_call', {
      'callId': currentCallId,
    });
    
    await _stopAudioStream();
    callState = CallState.ended;
    _callStateController.add(callState);
  }

  Future<void> _startAudioStream() async {
    await recorder.startRecorder(
      toStream: _onAudioData,
      codec: Codec.pcm16,
      sampleRate: 16000,
      numChannels: 1,
    );
  }

  Future<void> _stopAudioStream() async {
    await recorder.stopRecorder();
    await player.stopPlayer();
  }

  void _onAudioData(Uint8List data) {
    if (aesKey != null && iv != null) {
      // Шифрование аудиоданных
      final encryptedData = encryptionService.encryptAES(data, aesKey!, iv!);
      final hash = encryptionService.generateHash(data);
      
      socket.emit('audio_data', {
        'callId': currentCallId,
        'data': encryptionService.encodeBase64(encryptedData),
        'hash': hash,
      });
    }
  }

  void _handleAudioData(Map<String, dynamic> data) {
    try {
      final encryptedData = encryptionService.decodeBase64(data['data']);
      final receivedHash = data['hash'];
      
      // Дешифрование данных
      final decryptedData = encryptionService.decryptAES(
          encryptedData, aesKey!, iv!);
      
      // Проверка целостности
      final calculatedHash = encryptionService.generateHash(decryptedData);
      if (calculatedHash == receivedHash) {
        _audioDataController.add(decryptedData);
        // Воспроизведение аудио
        player.startPlayer(
          fromDataBuffer: decryptedData,
          codec: Codec.pcm16,
          sampleRate: 16000,
          numChannels: 1,
        );
      }
    } catch (e) {
      print('Error handling audio data: $e');
    }
  }

  void _handleIncomingCall(Map<String, dynamic> data) {
    currentCallId = data['callId'];
    remoteUserId = data['from'];
    
    // Получение ключей шифрования
    aesKey = encryptionService.decodeBase64(data['aesKey']);
    iv = encryptionService.decodeBase64(data['iv']);
    
    callState = CallState.ringing;
    _callStateController.add(callState);
  }

  void _handleCallAccepted(Map<String, dynamic> data) {
    callState = CallState.inCall;
    _callStateController.add(callState);
  }

  void _handleCallEnded(Map<String, dynamic> data) {
    _stopAudioStream();
    callState = CallState.ended;
    _callStateController.add(callState);
  }

  Stream<CallState> get callStateStream => _callStateController.stream;
  Stream<Uint8List> get audioDataStream => _audioDataController.stream;

  void dispose() {
    _callStateController.close();
    _audioDataController.close();
    socket.disconnect();
    player.closePlayer();
    recorder.closeRecorder();
  }
}
