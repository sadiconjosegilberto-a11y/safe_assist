import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_settings.dart';
import '../providers/sos_provider.dart';
import '../repository/safe_assist_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/common_widgets.dart';

class SosReadyScreen extends StatefulWidget {
  const SosReadyScreen({super.key});

  @override
  State<SosReadyScreen> createState() => _SosReadyScreenState();
}

class _SosReadyScreenState extends State<SosReadyScreen> {
  @override
  void initState() {
    super.initState();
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
    final sos = context.watch<SosProvider>();
    final repo = context.watch<SafeAssistRepository>();
    final settings = repo.appSettings;
    final profile = repo.userProfile;
    final loc = sos.locationResult;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SOS Ready to Send'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const NotSentWarningBanner(
            description:
                'Nothing is sent automatically. Tap Send SMS or Call MDRRMO below.',
          ),
          const SizedBox(height: 12),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'GPS Coordinates (Optional)',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (loc is LocationAvailable)
                      FilterChip(
                        selected: sos.includeGps,
                        label: Text(sos.includeGps ? 'Included' : 'Excluded'),
                        onSelected: sos.toggleIncludeGps,
                      )
                    else if (loc is LocationUnavailable)
                      TextButton.icon(
                        onPressed: sos.refreshLocation,
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Retry'),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                switch (loc) {
                  LocationLoading() => const Row(
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 8),
                        Text('Detecting GPS coordinates...'),
                      ],
                    ),
                  LocationAvailable() => Text(
                      '${loc.toPlainText()} (Plain text)',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  LocationUnavailable(:final reason) => Text(
                      reason,
                      style: const TextStyle(color: AppColors.amberDark),
                    ),
                },
                const SizedBox(height: 6),
                Text(
                  'Saved fallback: ${profile.formattedLocation()}',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PRE-FILLED EMERGENCY MESSAGE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.7,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.bgLight,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.dividerLight),
                  ),
                  child: SelectableText(
                    sos.formattedSosMessage,
                    style: const TextStyle(fontSize: 14, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          if (sos.isSirenPlaying) ...[
            const SizedBox(height: 12),
            SectionCard(
              color: AppColors.amberBg,
              borderColor: AppColors.amberBorder,
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Siren ringing',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.amberText,
                      ),
                    ),
                  ),
                  FilledButton(
                    onPressed: sos.stopSiren,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(110, 42),
                      backgroundColor: AppColors.amberDark,
                    ),
                    child: const Text('Stop Siren'),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              final res = await sos.sendPreFilledSms();
              if (context.mounted) {
                showActionSnackBar(context, res,
                    successMessage: 'Opened SMS app.');
              }
            },
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 62),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Send Pre-Filled SMS to MDRRMO'),
                Text(
                  "Opens your phone's SMS app (${settings.mdrrmoHotline})",
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.normal),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () async {
              final res = await sos.callMdrrmo();
              if (context.mounted) {
                showActionSnackBar(context, res,
                    successMessage: 'Opened Phone dialer.');
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.sosRed,
            ),
            child: const Text('Call MDRRMO Hotline'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () async {
              final res = await sos.copySosText();
              if (context.mounted) {
                showActionSnackBar(
                  context,
                  res,
                  successMessage:
                      'Emergency text copied for Messenger or relay.',
                );
              }
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: const BorderSide(color: AppColors.borderSubtle),
              backgroundColor: AppColors.surfaceWhite,
            ),
            child: const Text('Copy Text (For Messenger / No-Signal Relay)'),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text(
              'Details stay on this device until you tap Send or Call.',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}