import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../welcome/first_run.dart';

/// Stands for the words of the privacy policy in this version: the SHA-256 of
/// assets/legal/privacy-policy.md. A test fails until it matches the file, and
/// says what to put here. Written down, so that nothing is read or worked out
/// when Resow starts.
const policyNow =
    'addb99719a76ecc8069fa88214c0de0fa3ebca707818a4b210745e6b91064135';

/// The policy in 1.0.0, which did not write down what it showed. Never change
/// this one.
const policyOfFirstVersion =
    '0b188e6ef0069f196ee4511143656edb87a963ad23c4432bfe428a7486dd21d5';

const policyKey = 'policy';

/// Whether the privacy policy is another one than this person last had here.
/// Kept with the small choices of this device, which are in no backup.
class PolicySeen {
  PolicySeen({this.changed = false}) : _keep = null;

  /// Someone who has not started yet reads about the policy on Welcome. Someone
  /// who has, but with nothing written down, comes from 1.0.0.
  PolicySeen.saved(SharedPreferencesWithCache prefs, {String now = policyNow})
    : changed =
          (prefs.getBool(firstRunKey) ?? false) &&
          (prefs.getString(policyKey) ?? policyOfFirstVersion) != now,
      _keep = (() => prefs.setString(policyKey, now));

  bool changed;
  final Future<void> Function()? _keep;

  /// Read or dismissed.
  void finish() {
    if (!changed) return;
    changed = false;
    // If this cannot be kept, it is only said once more.
    unawaited(Future.sync(() => _keep?.call()).catchError((_) {}));
  }
}

/// Set in `main`. In tests nothing has changed.
final policySeenProvider = Provider<PolicySeen>((ref) => PolicySeen());
