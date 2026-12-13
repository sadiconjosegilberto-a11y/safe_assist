import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SOS Cancel Timer',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [3, 5, 10].map((sec) {
                    final selected = settings.sosCountdownSeconds == sec;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: sec == 10 ? 0 : 10),
                        child: FilledButton(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            repo.setSosCountdownSeconds(sec);
                          },
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 58),
                            backgroundColor: selected
                                ? AppColors.primaryBlue
                                : const Color(0xFFF1F5F9),
                            foregroundColor: selected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                          child: Text(
                            '$sec sec',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Loud Siren on SOS',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text(
                    'Sounds alarm when SOS starts',
                    style: TextStyle(fontSize: 16),
                  ),
                  value: settings.sirenEnabled,
                  onChanged: repo.setSirenEnabled,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    HapticFeedback.selectionClick();
                    final res = await sos.toggleTestSiren();
                    if (context.mounted) {
                      showActionSnackBar(
                        context,
                        res,
                        successMessage: sos.isSirenPlaying
                            ? 'Siren playing.'
                            : 'Siren stopped.',
                      );
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 56),
                    backgroundColor: AppColors.amberBg,
                    foregroundColor: AppColors.amberText,
                    side: const BorderSide(
                      color: AppColors.amberBorder,
                      width: 2,
                    ),
                  ),
                  icon: Icon(
                    sos.isSirenPlaying
                        ? Icons.stop_rounded
                        : Icons.volume_up_rounded,
                    size: 24,
                  ),
                  label: Text(
                    sos.isSirenPlaying ? 'Stop Siren' : 'Test Siren',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'After SOS Timer Ends',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                SelectableOptionCard(
                  title: 'Open Pre-Filled SMS',
                  subtitle: 'Best for weak signal',
                  selected: !settings.defaultSosHandoffCall,
                  onTap: () => repo.setDefaultSosHandoffCall(false),
                ),
                const SizedBox(height: 10),
                SelectableOptionCard(
                  title: 'Open Phone Call',
                  subtitle: 'Dial MDRRMO directly',
                  selected: settings.defaultSosHandoffCall,
                  onTap: () => repo.setDefaultSosHandoffCall(true),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}