import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class SecurityService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  static const _privKeyStorageKey = 'aurex_hw_ecdsa_priv_b64';
  static const _pubKeyStorageKey = 'aurex_hw_ecdsa_pub_spki_b64';

  static final _algorithm = Ecdsa.p256(Sha256());

  static Future<String> getDeviceFingerprint() async {
    final deviceInfo = DeviceInfoPlugin();
    String rawId = 'unknown_device';
    if (Platform.isAndroid) {
      final android = await deviceInfo.androidInfo;
      rawId = '${android.id}_${android.fingerprint}_${android.hardware}_${android.model}';
    }
    return sha256.convert(utf8.encode(rawId)).toString();
  }

  static Future<String> getOrCreatePublicKeySpki() async {
    final existingPub = await _storage.read(key: _pubKeyStorageKey);
    final existingPriv = await _storage.read(key: _privKeyStorageKey);
    if (existingPub != null && existingPriv != null) {
      return existingPub;
    }

    final keyPair = await _algorithm.newKeyPair();
    final extracted = await keyPair.extract();
    final pubKey = await keyPair.extractPublicKey();

    final spkiHeader = <int>[
      0x30, 0x59, 0x30, 0x13, 0x06, 0x07, 0x2A, 0x86, 0x48, 0xCE, 0x3D, 0x02,
      0x01, 0x06, 0x08, 0x2A, 0x86, 0x48, 0xCE, 0x3D, 0x03, 0x01, 0x07, 0x03,
      0x42, 0x00, 0x04,
    ];
    final spkiBytes = <int>[...spkiHeader, ...pubKey.x, ...pubKey.y];
    final pubSpkiB64 = base64Encode(spkiBytes);
    final privB64 = base64Encode(extracted.d);

    await _storage.write(key: _privKeyStorageKey, value: privB64);
    await _storage.write(key: _pubKeyStorageKey, value: pubSpkiB64);
    return pubSpkiB64;
  }

  static Future<String> signPayload(String rawJsonBody) async {
    final privB64 = await _storage.read(key: _privKeyStorageKey);
    final pubSpkiB64 = await _storage.read(key: _pubKeyStorageKey);
    if (privB64 == null || pubSpkiB64 == null) {
      throw Exception('Device hardware key not initialized');
    }

    final spkiBytes = base64Decode(pubSpkiB64);
    final x = spkiBytes.sublist(27, 59);
    final y = spkiBytes.sublist(59, 91);

    final keyPair = EcKeyPairData(
      d: base64Decode(privB64),
      x: x,
      y: y,
      type: KeyPairType.p256,
    );

    final signature = await _algorithm.sign(
      utf8.encode(rawJsonBody),
      keyPair: keyPair,
    );
    return base64Encode(signature.bytes);
  }

  static Future<bool> authenticateBiometrics() async {
    final auth = LocalAuthentication();
    final canCheck = await auth.canCheckBiometrics || await auth.isDeviceSupported();
    if (!canCheck) return true;
    return auth.authenticate(
      localizedReason: 'Verify identity to authorize Aurex withdrawal',
      options: const AuthenticationOptions(biometricOnly: false, stickyAuth: true),
    );
  }

  static String? checkFreezeError(Map<String, dynamic>? profile) {
    final raw = profile?['withdraw_frozen_until'];
    if (raw == null) return null;
    final until = DateTime.tryParse(raw.toString());
    if (until != null && until.isAfter(DateTime.now())) {
      final diff = until.difference(DateTime.now());
      final hrs = diff.inHours;
      final mins = diff.inMinutes % 60;
      return 'Security Freeze Active: Withdrawals locked for ${hrs}h ${mins}m due to recent password/wallet change.';
    }
    return null;
  }
}
