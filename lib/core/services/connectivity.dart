import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cheap reachability check, used to fail fast before slow AI calls.
abstract interface class ConnectivityService {
  Future<bool> get isOnline;
}

class DnsConnectivityService implements ConnectivityService {
  const DnsConnectivityService();

  @override
  Future<bool> get isOnline async {
    try {
      final result = await InternetAddress.lookup('firestore.googleapis.com')
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    }
  }
}

final connectivityProvider = Provider<ConnectivityService>(
  (_) => const DnsConnectivityService(),
);
