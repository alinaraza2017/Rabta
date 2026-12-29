import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../errors/app_exception.dart';
import '../utils/validators.dart';

/// Opens other apps with text prefilled. Rabta itself never sends anything.
abstract class ExternalLauncher {
  const ExternalLauncher();

  Future<void> open(Uri uri);

  Future<void> whatsApp(String phone, String text) {
    final number = Validators.whatsAppNumber(phone);
    if (number == null) {
      throw const ValidationException(
        'Add a valid phone number to this partner first.',
      );
    }
    return open(whatsAppUri(number, text));
  }

  Future<void> email(String to, {String subject = '', String body = ''}) {
    if (Validators.email(to) != null) {
      throw const ValidationException(
        'Add a valid email address to this partner first.',
      );
    }
    return open(emailUri(to.trim(), subject, body));
  }

  static Uri whatsAppUri(String number, String text) =>
      Uri.parse('https://wa.me/$number?text=${Uri.encodeComponent(text)}');

  /// Built by hand: `Uri(queryParameters:)` would encode spaces as "+".
  static Uri emailUri(String to, String subject, String body) => Uri.parse(
    'mailto:$to?subject=${Uri.encodeComponent(subject)}'
    '&body=${Uri.encodeComponent(body)}',
  );
}

class UrlExternalLauncher extends ExternalLauncher {
  const UrlExternalLauncher();

  @override
  Future<void> open(Uri uri) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      throw UnknownException(message: _noApp, cause: e);
    }
    if (!opened) throw const UnknownException(message: _noApp);
  }

  static const _noApp = 'No app on this phone can open that.';
}

final externalLauncherProvider = Provider<ExternalLauncher>(
  (_) => const UrlExternalLauncher(),
);
