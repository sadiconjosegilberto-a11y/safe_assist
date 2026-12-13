import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/sos_provider.dart';
import '../repository/safe_assist_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/common_widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<SafeAssistRepository>();
    final sos = context.watch<SosProvider>();
    final settings = repo.appSettings;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SOS Cancel Countdown',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Time allowed to cancel an accidental SOS press',
                  style:
                      TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [3, 5, 10].map((sec) {
                    final selected = settings.sosCountdownSeconds == sec;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: sec == 10 ? 0 : 8),
                        child: FilledButton(
                          onPressed: () => repo.setSosCountdownSeconds(sec),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 46),
                            backgroundColor: selected
                                ? AppColors.primaryBlue
                                : const Color(0xFFF1F5F9),
                            foregroundColor: selected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                          child: Text(
                            sec == 5 ? '5 sec (Default)' : '$sec sec',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Longer timers help users who need extra reaction time.',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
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
                        'Emergency Siren',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Switch(
                      value: settings.sirenEnabled,
                      onChanged: repo.setSirenEnabled,
                    ),
                  ],
                ),
                const Text(
                  'Plays as loud as your phone allows when SOS countdown ends. Auto-enabled for Mobility profile.',
                  style:
                      TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: sos.toggleTestSiren,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 46),
                    backgroundColor: AppColors.amberBg,
                    foregroundColor: AppColors.amberText,
                    side: const BorderSide(color: AppColors.amberBorder),
                  ),
                  child: Text(
                    sos.isSirenPlaying
                        ? 'Stop Siren Audio'
                        : 'Test / Stop Siren Audio',
                  ),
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
                  'Default SOS Handoff',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                RadioListTile<bool>(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Pre-filled SMS (Best for weak signal)'),
                  value: false,
                  groupValue: settings.defaultSosHandoffCall,
                  onChanged: (val) {
                    if (val != null) repo.setDefaultSosHandoffCall(val);
                  },
                ),
                RadioListTile<bool>(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Direct Phone Call Screen'),
                  value: true,
                  groupValue: settings.defaultSosHandoffCall,
                  onChanged: (val) {
                    if (val != null) repo.setDefaultSosHandoffCall(val);
                  },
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
                  'GPS Coordinates in SOS',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Preview detected coordinates before sending. Automatically falls back to saved Barangay & landmarks indoors.',
                  style:
                      TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Status: Ask / Preview before sending (Recommended)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBlue,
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