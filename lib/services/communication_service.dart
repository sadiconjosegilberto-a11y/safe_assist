import 'package:flutter/foundation.dart';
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
  static const MethodChannel _channel = MethodChannel('safe_assist/comm');
  static const String mdrrmoPageUsername = 'E.O.C.MARAMAG';
  static const String mdrrmoPageName = 'MDRRMO Maramag (E.O.C.MARAMAG)';

  static bool _isLikelyLandline(String digits) {
    if (digits.startsWith('088') ||
        digits.startsWith('6388') ||
        digits.startsWith('+6388')) {
      return true;
    }
    final bare = digits.replaceFirst('+', '');
    return bare.length == 7 && !bare.startsWith('9');
  }

  static Future<ActionResult> copyToClipboard(String text) async {
    if (text.trim().isEmpty) {
      return const ActionError('Nothing to copy.');
    }
    try {
      await Clipboard.setData(ClipboardData(text: text));
      return const ActionSuccess();
    } catch (_) {
      return const ActionError(
        'Clipboard unavailable on this device. Please take a screenshot instead.',
      );
    }
  }

  static Future<ActionResult> openDialer(String phoneNumber) async {
    final cleaned = phoneNumber.trim();
    if (cleaned.isEmpty) {
      return const ActionError('No phone number assigned.');
    }
    final uri = Uri(scheme: 'tel', path: cleaned);
    try {
      if (!await canLaunchUrl(uri)) {
        return ActionError(
          'Calling is not supported on this device. Number: $cleaned',
        );
      }
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return const ActionSuccess();
      return ActionError(
        'Could not open Phone app. Dial $cleaned manually.',
      );
    } on PlatformException {
      return ActionError(
        'Phone calls are restricted on this device. Dial $cleaned manually.',
      );
    } catch (_) {
      return ActionError(
        'Phone app unavailable. Dial $cleaned manually.',
      );
    }
  }

  static Future<ActionResult> openSmsApp(
    List<String> phoneNumbers,
    String messageBody,
  ) async {
    final cleaned = phoneNumbers
        .map((phone) => phone.replaceAll(RegExp(r'[^0-9+]'), ''))
        .where((phone) => phone.isNotEmpty)
        .toSet()
        .toList();

    if (messageBody.trim().isNotEmpty) {
      await copyToClipboard(messageBody);
    }

    if (cleaned.isEmpty) {
      return const ActionError(
        'Cannot start SMS: No recipient phone number saved.',
      );
    }

    final recipient = cleaned.first;

    if (_isLikelyLandline(recipient)) {
      return ActionError(
        'Cannot text $recipient (landline number). SOS copied—tap Call instead.',
      );
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        await _channel.invokeMethod<bool>('openSms', <String, dynamic>{
          'recipient': recipient,
          'body': messageBody,
        });
        return const ActionSuccess();
      } on PlatformException catch (e) {
        return ActionError(
          e.message ??
              'Could not start SMS conversation. SOS copied—paste manually or Call.',
        );
      } catch (_) {
      }
    }

    final encodedBody = Uri.encodeComponent(messageBody);
    final uri = Uri.parse('smsto:$recipient?body=$encodedBody');
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (launched) return const ActionSuccess();
      return const ActionError(
        'Could not start SMS conversation. SOS message copied—paste manually.',
      );
    } catch (_) {
      return const ActionError(
        'Messages app unavailable. SOS message copied—paste manually.',
      );
    }
  }

  static Future<ActionResult> openMdrrmoMessenger({
    String? prefillMessage,
  }) async {
    final hasPrefill =
        prefillMessage != null && prefillMessage.trim().isNotEmpty;

    if (hasPrefill) {
      await copyToClipboard(prefillMessage.trim());
    }

    final messengerUri = Uri(
      scheme: 'https',
      host: 'm.me',
      path: mdrrmoPageUsername,
      queryParameters: hasPrefill ? {'text': prefillMessage.trim()} : null,
    );

    final facebookPageUri =
        Uri.parse('https://www.facebook.com/$mdrrmoPageUsername');

    try {
      if (await canLaunchUrl(messengerUri)) {
        final openedMessenger = await launchUrl(
          messengerUri,
          mode: LaunchMode.externalApplication,
        );
        if (openedMessenger) return const ActionSuccess();
      }

      if (await canLaunchUrl(facebookPageUri)) {
        final openedFacebook = await launchUrl(
          facebookPageUri,
          mode: LaunchMode.externalApplication,
        );
        if (openedFacebook) return const ActionSuccess();
      }
    } catch (_) {
    }

    if (!hasPrefill) {
      await copyToClipboard(mdrrmoPageName);
    }

    return ActionError(
      hasPrefill
          ? 'Messenger could not open (offline or not installed). Your SOS message was copied—use SMS or Call instead.'
          : 'Messenger could not open (offline or not installed). "$mdrrmoPageName" was copied—use SMS or Call instead.',
    );
  }
}