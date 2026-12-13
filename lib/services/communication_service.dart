import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

sealed class ActionResult {
  const ActionResult();
}

final class ActionSuccess extends ActionResult {
  const ActionSuccess();
}

final class ActionError extends ActionResult {
  final String message;
  const ActionError(this.message);
}

class CommunicationService {
  static Future<ActionResult> copyToClipboard(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      return const ActionSuccess();
    } catch (e) {
      return ActionError('Could not copy text: $e');
    }
  }

  static Future<ActionResult> openDialer(String phoneNumber) async {
    final cleaned = phoneNumber.trim();
    if (cleaned.isEmpty) {
      return const ActionError('No phone number is configured.');
    }
    final uri = Uri(scheme: 'tel', path: cleaned);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return const ActionSuccess();
      return const ActionError(
        'No calling application found on this device. You can copy the number instead.',
      );
    } catch (e) {
      return ActionError('Unable to open phone dialer: $e');
    }
  }

  static Future<ActionResult> openSmsApp(
    List<String> phoneNumbers,
    String messageBody,
  ) async {
    final cleaned = phoneNumbers
        .map((num) => num.replaceAll(RegExp(r'[^0-9+]'), ''))
        .where((num) => num.isNotEmpty)
        .toSet()
        .toList();

    final recipientsPart = cleaned.join(';');
    final encodedBody = Uri.encodeComponent(messageBody);
    final uri = Uri.parse('smsto:$recipientsPart?body=$encodedBody');

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return const ActionSuccess();
      return const ActionError('No SMS app found. Copy your message instead.');
    } catch (e) {
      return ActionError('Unable to open SMS app: $e');
    }
  }
}