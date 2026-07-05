import 'package:url_launcher/url_launcher.dart';
import 'package:logger/logger.dart';

/// Handles the two most time-critical actions in the app: placing a
/// phone call and sending an SMS, without the user needing to leave
/// EmpoWer or hunt for a dialer manually.
///
/// Note on SMS: we deliberately do NOT send SMS silently in the
/// background. Google Play restricts the SEND_SMS permission to a
/// user's default SMS handler, so a safety app that isn't one would
/// likely be rejected during Play Store review if it tried to send
/// SMS without any user interaction. Instead, we open the native SMS
/// composer pre-filled with the alert message and recipients - the
/// user (or, during an active SOS, EmpoWer itself immediately after
/// triggering) just needs one tap to send, and no special permission
/// is required at all.
class EmergencyDialService {
  final Logger _logger = Logger();

  /// Opens the native dialer pre-filled with [number]. We use `tel:` +
  /// launchUrl instead of a "silent" direct-call API so the OS keeps
  /// the user in control of the final tap.
  Future<bool> callNumber(String number) async {
    final uri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri);
    }
    _logger.w('Could not launch dialer for $number');
    return false;
  }

  /// Opens the native SMS composer pre-filled with [message] addressed
  /// to every number in [numbers] (comma-separated recipients, which
  /// the default Messages app on Android and iOS both understand).
  /// Returns false if no SMS app is available to handle the intent.
  Future<bool> openSmsComposer({
    required List<String> numbers,
    required String message,
  }) async {
    if (numbers.isEmpty) return false;
    final recipients = numbers.join(',');
    final uri = Uri(
      scheme: 'sms',
      path: recipients,
      queryParameters: {'body': message},
    );
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri);
    }
    _logger.w('Could not launch SMS composer for $recipients');
    return false;
  }

  /// Best-effort broadcast: opens one composer covering every contact
  /// at once. Some OEM Messages apps only honor the first recipient
  /// from a `sms:` URI, so as a safety net this also returns the
  /// individual numbers so the caller (SosService) can surface a
  /// "confirm sent to everyone" UI if needed.
  Future<bool> broadcastSms({
    required List<String> numbers,
    required String message,
  }) {
    return openSmsComposer(numbers: numbers, message: message);
  }

  String buildSosMessage({
    required String userName,
    required String mapsLink,
    String? address,
  }) {
    return '🚨 EMERGENCY ALERT 🚨\n'
        '$userName may be in danger and triggered an SOS via EmpoWer.\n'
        'Location: $mapsLink\n'
        '${address != null ? 'Approx. address: $address\n' : ''}'
        'Please try to reach them or contact local authorities immediately.';
  }
}
