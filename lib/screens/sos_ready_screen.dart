import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/app_settings.dart';
import '../providers/sos_provider.dart';
import '../repository/safe_assist_repository.dart';
import '../services/communication_service.dart';
import '../theme/app_colors.dart';
import '../widgets/common_widgets.dart';

class SosReadyScreen extends StatefulWidget {
  const SosReadyScreen({super.key});

  @override
  State<SosReadyScreen> createState() => _SosReadyScreenState();
}

class _SosReadyScreenState extends State<SosReadyScreen> {
  int _lastHandledGpsErrorId = 0;

  @override
  void initState() {
    super.initState();
    final sos = context.read<SosProvider>();
    _lastHandledGpsErrorId = sos.gpsErrorEventId;
    if (sos.locationResult is LocationUnavailable) {
      final reason = (sos.locationResult as LocationUnavailable).reason;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) showActionSnackBar(context, ActionError(reason));
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final repo = context.read<SafeAssistRepository>();
      if (repo.appSettings.defaultSosHandoffCall) {
        final res = await context.read<SosProvider>().callMdrrmo();
        if (mounted) showActionSnackBar(context, res);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final sos = context.watch<SosProvider>();
    final repo = context.watch<SafeAssistRepository>();
    final profile = repo.userProfile;
    final primaryContact = sos.primaryContact;

    if (sos.gpsErrorEventId != _lastHandledGpsErrorId) {
      _lastHandledGpsErrorId = sos.gpsErrorEventId;
      final loc = sos.locationResult;
      if (loc is LocationUnavailable) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            showActionSnackBar(context, ActionError(loc.reason));
          }
        });
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Send SOS')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          const NotSentWarningBanner(
            description: 'Not sent yet. Tap Send SMS or Call below.',
          ),
          if (sos.isSirenPlaying) ...[
            const SizedBox(height: 14),
            SectionCard(
              color: p.amberBg,
              borderColor: p.amberBorder,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Siren Playing',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: p.amberText,
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: () async {
                      HapticFeedback.selectionClick();
                      await sos.stopSiren();
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(124, 52),
                      backgroundColor: p.amberAction,
                    ),
                    child: const Text('Stop Siren'),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () async {
              HapticFeedback.heavyImpact();
              final res = await sos.sendPreFilledSms();
              if (context.mounted) {
                showActionSnackBar(
                  context,
                  res,
                  successMessage: 'Opened Messages for MDRRMO.',
                );
              }
            },
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 68),
            ),
            icon: const Icon(Icons.sms_rounded, size: 28),
            label: const Text('Send SOS Text (MDRRMO)'),
          ),
          if (primaryContact != null) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                HapticFeedback.selectionClick();
                final res = await sos.sendSmsToPrimaryContact();
                if (context.mounted) {
                  showActionSnackBar(
                    context,
                    res,
                    successMessage:
                        'Opened Messages for ${primaryContact.name}.',
                  );
                }
              },
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 60),
              ),
              icon: Icon(
                Icons.sms_outlined,
                size: 24,
                color: p.primaryDark,
              ),
              label: Text('Text ${primaryContact.name}'),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () async {
              HapticFeedback.heavyImpact();
              final res = await sos.callMdrrmo();
              if (context.mounted) {
                showActionSnackBar(
                  context,
                  res,
                  successMessage: 'Opened Phone dialer.',
                );
              }
            },
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 64),
              backgroundColor: p.sosRed,
            ),
            icon: const Icon(Icons.call_rounded, size: 28),
            label: const Text('Call MDRRMO'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              HapticFeedback.selectionClick();
              final res = await sos.copySosText();
              if (context.mounted) {
                showActionSnackBar(
                  context,
                  res,
                  successMessage: 'SOS message copied.',
                );
              }
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 58),
            ),
            icon: const Icon(Icons.copy_rounded, size: 24),
            label: const Text('Copy Message'),
          ),
          const SizedBox(height: 16),
          GpsToggleCard(
            includeGps: sos.includeGps,
            locationResult: sos.locationResult,
            onToggle: sos.toggleIncludeGps,
            onRetry: sos.refreshLocation,
            fallbackAddress: profile.formattedLocation(),
          ),
          const SizedBox(height: 16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Message Preview',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: p.subtleBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.borderSubtle, width: 1.5),
                  ),
                  child: SelectableText(
                    sos.formattedSosMessage,
                    style: TextStyle(
                      fontSize: 17,
                      height: 1.45,
                      color: p.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}