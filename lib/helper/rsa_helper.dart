// rsa_helper.dart
import 'dart:convert' show base64;
import 'dart:math' show Random, min;
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' hide SecureRandom;
import 'package:pointycastle/key_generators/rsa_key_generator.dart';
import 'package:pointycastle/pointycastle.dart';

class RsaHelper {
  // Generate RSA key pair and return as RsaKeyPair
  static RsaKeyPair generate({int bits = 2048}) {
    final RSAKeyGenerator keyGen = RSAKeyGenerator();
    final RSAKeyGeneratorParameters keyGenParams =
        RSAKeyGeneratorParameters(BigInt.from(65537), bits, 64);

    // Secure seed for Fortuna
    final Uint8List seed = Uint8List.fromList(
      List<int>.generate(32, (_) => Random.secure().nextInt(256)),
    );
    final SecureRandom secureRandom = SecureRandom('Fortuna')
      ..seed(KeyParameter(seed));

    keyGen.init(ParametersWithRandom(keyGenParams, secureRandom));
    final AsymmetricKeyPair<PublicKey, PrivateKey> keyPair =
        keyGen.generateKeyPair();

    final RSAPublicKey publicKey = keyPair.publicKey as RSAPublicKey;
    final RSAPrivateKey privateKey = keyPair.privateKey as RSAPrivateKey;

    final Encrypter encrypter =
        Encrypter(RSA(publicKey: publicKey, privateKey: privateKey));
    return RsaKeyPair(publicKey, privateKey, encrypter);
  }
}

class RsaKeyPair {
  final RSAPublicKey publicKey;
  final RSAPrivateKey privateKey;
  final Encrypter encrypter;

  RsaKeyPair(this.publicKey, this.privateKey, this.encrypter);

  // Encrypt data with public key
  String encrypt(String data) => encrypter.encrypt(data).base64;

  // Decrypt data with private key
  String decrypt(String encryptedData) =>
      encrypter.decrypt(Encrypted.fromBase64(encryptedData));

  /// Encodes the public key as SubjectPublicKeyInfo PEM (BEGIN PUBLIC KEY)
  String encodePublicKeyToPem() {
    if (publicKey.modulus == null || publicKey.exponent == null) {
      throw StateError('Public key modulus or exponent is null');
    }

    // Algorithm identifier sequence for rsaEncryption OID + NULL
    final ASN1Sequence algorithmSeq = ASN1Sequence();
    final ASN1Object algorithmAsn1Obj = ASN1Object.fromBytes(
      Uint8List.fromList(<int>[
        0x06, 0x09, // OID tag + length
        0x2a, 0x86, 0x48, 0x86, 0xf7, 0x0d, 0x01, 0x01,
        0x01, // 1.2.840.113549.1.1.1
      ]),
    );
    final ASN1Object paramsAsn1Obj =
        ASN1Object.fromBytes(Uint8List.fromList(<int>[0x05, 0x00])); // NULL
    algorithmSeq.add(algorithmAsn1Obj);
    algorithmSeq.add(paramsAsn1Obj);

    // Inner public key sequence (modulus, exponent)
    final ASN1Sequence publicKeySeq = ASN1Sequence();
    publicKeySeq.add(ASN1Integer(publicKey.modulus));
    publicKeySeq.add(ASN1Integer(publicKey.exponent));
    final Uint8List publicKeySeqBytes = publicKeySeq.encode();

    // BIT STRING requires a leading "unused bits" byte (0x00)
    final Uint8List combined = Uint8List(publicKeySeqBytes.length + 1);
    combined[0] = 0x00;
    combined.setRange(1, combined.length, publicKeySeqBytes);

    // For PointyCastle: pass the raw bytes via stringValues
    final ASN1BitString publicKeySeqBitString =
        ASN1BitString(stringValues: combined);

    // Top-level SubjectPublicKeyInfo: SEQUENCE { algorithm, bitstring }
    final ASN1Sequence topLevelSeq = ASN1Sequence();
    topLevelSeq.add(algorithmSeq);
    topLevelSeq.add(publicKeySeqBitString);

    // Base64 PEM formatting (64 char lines) with trailing newline
    final String dataBase64 = base64.encode(topLevelSeq.encode());
    final StringBuffer buf = StringBuffer();
    for (int i = 0; i < dataBase64.length; i += 64) {
      buf.writeln(dataBase64.substring(i, min(i + 64, dataBase64.length)));
    }
    final String formattedBase64 = buf.toString().trimRight();

    return '-----BEGIN PUBLIC KEY-----\n$formattedBase64\n-----END PUBLIC KEY-----\n';
  }
}
