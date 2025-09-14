import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:pointycastle/pointycastle.dart';
import 'package:pointycastle/export.dart';
import 'package:pointycastle/asymmetric/api.dart';
import 'package:crypto/crypto.dart';

class EncryptionService {
  static const int aesKeySize = 256;
  static const int ivLength = 16;

  // Генерация ключей RSA
  AsymmetricKeyPair<RSAPublicKey, RSAPrivateKey> generateRSAKeyPair() {
    final keyGen = KeyGenerator('RSA')
      ..init(ParametersWithRandom(
          RSAKeyGeneratorParameters(BigInt.from(65537), 2048, 64),
          SecureRandom()));
    return keyGen.generateKeyPair();
  }

  // Шифрование AES
  Uint8List encryptAES(Uint8List data, Uint8List key, Uint8List iv) {
    final cipher = CBCBlockCipher(AESEngine());
    final params = PaddedBlockCipherParameters(
        ParametersWithIV(KeyParameter(key), iv), null);
    final paddedCipher = PaddedBlockCipherImpl(
        PKCS7Padding(), cipher);
    
    paddedCipher.init(true, params);
    return paddedCipher.process(data);
  }

  // Дешифрование AES
  Uint8List decryptAES(Uint8List encryptedData, Uint8List key, Uint8List iv) {
    final cipher = CBCBlockCipher(AESEngine());
    final params = PaddedBlockCipherParameters(
        ParametersWithIV(KeyParameter(key), iv), null);
    final paddedCipher = PaddedBlockCipherImpl(
        PKCS7Padding(), cipher);
    
    paddedCipher.init(false, params);
    return paddedCipher.process(encryptedData);
  }

  // Генерация случайного ключа AES
  Uint8List generateAESKey() {
    final random = SecureRandom();
    final key = Uint8List(aesKeySize ~/ 8);
    random.nextBytes(key);
    return key;
  }

  // Генерация IV
  Uint8List generateIV() {
    final random = SecureRandom();
    final iv = Uint8List(ivLength);
    random.nextBytes(iv);
    return iv;
  }

  // Хеширование для проверки целостности
  String generateHash(Uint8List data) {
    return sha256.convert(data).toString();
  }

  // Кодирование/декодирование Base64
  String encodeBase64(Uint8List data) {
    return base64Encode(data);
  }

  Uint8List decodeBase64(String data) {
    return base64Decode(data);
  }
}
