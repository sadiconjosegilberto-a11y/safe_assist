import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/enums.dart';
import '../providers/sos_provider.dart';
import '../repository/safe_assist_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/common_widgets.dart';

class SosCountdownScreen extends StatelessWidget {
  const SosCountdownScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sos = context.watch<SosProvider>();
    final repo = context.watch<SafeAssistRepository>();
    final profile = repo.userProfile;
    final caregiver = repo.appSettings.caregiverModeEnabled;
    final progress = sos.totalSeconds > 0
        ? sos.remainingSeconds / sos.totalSeconds
        : 0.0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        await sos.cancelCountdown();
        if (context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text(
            'SafeAssist — SOS Triggered',
            style: TextStyle(
              color: AppColors.sosRedDark,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const NotSentWarningBanner(
                description:
                    'Preparing Emergency Request... Opens pre-filled message when timer reaches 0.',
              ),
              const Spacer(),
              SizedBox(
                width: 210,
                height: 210,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 210,
                      height: 210,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 10,
                        backgroundColor: AppColors.sosRedHalo,
                        color: AppColors.sosRed,
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${sos.remainingSeconds}',
                          style: const TextStyle(
                            fontSize: 64,
                            fontWeight: FontWeight.w900,
                            color: AppColors.sosRed,
                          ),
                        ),
                        const Text(
                          'seconds remaining',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (sos.isSirenPlaying) ...[
                SectionCard(
                  color: AppColors.amberBg,
                  borderColor: AppColors.amberBorder,
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Siren Active (Device Max)',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.amberText,
                              ),
                            ),
                            Text(
                              'Attracting nearby help',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.amberDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: sos.stopSiren,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(110, 44),
                          backgroundColor: AppColors.amberDark,
                        ),
                        child: const Text('Stop Siren'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ATTACHED FROM SAVED PROFILE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.7,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      caregiver
                          ? 'Location: Caregiver Mode (GPS if available)'
                          : 'Location: ${profile.formattedLocation()}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    if (!caregiver &&
                        (profile.mobilityProfile != MobilityProfile.general ||
                            profile.assistanceNotes.isNotEmpty)) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Needs: ${[
                          if (profile.mobilityProfile != MobilityProfile.general)
                            profile.mobilityProfile.displayName,
                          if (profile.assistanceNotes.isNotEmpty)
                            profile.assistanceNotes,
                        ].join(' • ')}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  await sos.cancelCountdown();
                  if (context.mounted) Navigator.of(context).pop();
                },
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 64),
                  backgroundColor: AppColors.cancelDark,
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'CANCEL SOS',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                    ),
                    Text(
                      'Tap to stop immediately',
                      style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.normal),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Cancelling contacts no one. Nothing has been sent yet.',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}