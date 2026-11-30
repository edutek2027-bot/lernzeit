import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Hashes and verifies the 4-digit parent PIN.
///
/// The PIN is never stored in plain text: we keep a random salt plus an
/// iterated SHA-256 hash. A 4-digit PIN can of course be brute-forced by
/// someone with access to the raw device storage – the goal is to keep
/// children out of the parent area, not to protect secrets.
class PinService {
  static const _iterations = 10000;

  static bool isValidPin(String pin) => RegExp(r'^\d{4}$').hasMatch(pin);

  static String newSalt([Random? random]) {
    final rng = random ?? Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return base64Url.encode(bytes);
  }

  static String hash(String pin, String salt) {
    List<int> digest = utf8.encode('$salt:$pin');
    for (var i = 0; i < _iterations; i++) {
      digest = sha256.convert(digest).bytes;
    }
    return base64Url.encode(digest);
  }

  static bool verify(String pin, {required String salt, required String hash}) {
    final candidate = PinService.hash(pin, salt);
    // Constant-time comparison.
    if (candidate.length != hash.length) return false;
    var diff = 0;
    for (var i = 0; i < candidate.length; i++) {
      diff |= candidate.codeUnitAt(i) ^ hash.codeUnitAt(i);
    }
    return diff == 0;
  }
}
