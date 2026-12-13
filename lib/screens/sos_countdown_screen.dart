import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/sos_provider.dart';
import '../repository/safe_assist_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/common_widgets.dart';

class SosCountdownScreen extends StatelessWidget {
  const SosCountdownScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final sos = context.watch<SosProvider>();
    final repo = context.watch<SafeAssistRepository>();
    final profile = repo.userProfile;
    final caregiver = repo.appSettings.caregiverModeEnabled;
    final progress =
        sos.totalSeconds > 0 ? sos.remainingSeconds / sos.totalSeconds : 0.0;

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
          title: Text(
            'SOS Starting',
            style: TextStyle(
              color: p.sosBannerText,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 20),
            child: Column(
              children: [
                const NotSentWarningBanner(
                  description: 'Not sent yet. Opens SOS screen at 0.',
                ),
                const Spacer(),
                SizedBox(
                  width: 224,
                  height: 224,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 224,
                        height: 224,
                        child: CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 12,
                          backgroundColor: p.sosRedHalo,
                          color: p.sosRed,
                        ),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${sos.remainingSeconds}',
                            style: TextStyle(
                              fontSize: 76,
                              fontWeight: FontWeight.w900,
                              color: p.sosBannerText,
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'SECONDS',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: p.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                SectionCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        color: p.primaryDark,
                        size: 26,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          caregiver
                              ? 'Location: GPS (Someone else)'
                              : profile.formattedLocation(),
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    HapticFeedback.heavyImpact();
                    await sos.cancelCountdown();
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 74),
                    backgroundColor: p.cancelBg,
                    foregroundColor: p.cancelText,
                    side: BorderSide(color: p.borderSubtle, width: 1.5),
                  ),
                  child: const Text(
                    'CANCEL SOS',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}