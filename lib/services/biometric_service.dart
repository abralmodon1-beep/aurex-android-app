import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class BiometricService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );
  static const _privKey = 'aurex_hw_ecdsa_priv_b64';
  static const _pubKey = 'aurex_hw_ecdsa_pub_spki_b64';
  static final _algo = Ecdsa.p256(Sha256());

  static Future<String> getDeviceFingerprint() async {
    final info = DeviceInfoPlugin();
    String raw = 'unknown_device';
    if (Platform.isAndroid) {
      final a = await info.androidInfo;
      raw = '${a.id}_${a.fingerprint}_${a.hardware}_${a.model}';
    }
    return sha256.convert(utf8.encode(raw)).toString();
  }

  static Future<String> signPayload(String rawJson) async {
    final priv = await _storage.read(key: _privKey);
    final pub = await _storage.read(key: _pubKey);
    if (priv == null || pub == null) throw Exception('Key not initialized');
    final spki = base64Decode(pub);
    final kp = EcKeyPairData(
      d: base64Decode(priv),
      x: spki.sublist(27, 59),
      y: spki.sublist(59, 91),
      type: KeyPairType.p256,
    );
    final sig = await _algo.sign(utf8.encode(rawJson), keyPair: kp);
    return base64Encode(sig.bytes);
  }

  static Future<bool> authenticate() async {
    final auth = LocalAuthentication();
    final can = await auth.canCheckBiometrics || await auth.isDeviceSupported();
    if (!can) return true;
    return auth.authenticate(
      localizedReason: 'Verify identity to authorize Aurex payout',
      options: const AuthenticationOptions(biometricOnly: false, stickyAuth: true),
    );
  }

  static String? checkFreezeError(Map<String, dynamic>? profile) {
    final raw = profile?['withdraw_frozen_until'];
    if (raw == null) return null;
    final until = DateTime.tryParse(raw.toString());
    if (until != null && until.isAfter(DateTime.now())) {
      final d = until.difference(DateTime.now());
      return 'Security Freeze: Locked for ${d.inHours}h ${d.inMinutes % 60}m.';
    }
    return null;
  }
}
