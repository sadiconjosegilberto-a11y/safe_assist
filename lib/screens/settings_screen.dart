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
    final p = AppPalette.of(context);
    final repo = context.watch<SafeAssistRepository>();
    final sos = context.watch<SosProvider>();
    final settings = repo.appSettings;
    final themeMode = repo.themeMode;

    final themeHint = switch (themeMode) {
      ThemeMode.system => "Follows your phone's Light or Dark mode",
      ThemeMode.light => 'High-contrast Light mode for bright daylight',
      ThemeMode.dark => 'Low-glare Dark mode for night & power outages',
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Display Theme',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  themeHint,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    (ThemeMode.system, 'System'),
                    (ThemeMode.light, 'Light'),
                    (ThemeMode.dark, 'Dark'),
                  ].map((entry) {
                    final mode = entry.$1;
                    final label = entry.$2;
                    final selected = themeMode == mode;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: mode == ThemeMode.dark ? 0 : 10,
                        ),
                        child: FilledButton(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            repo.setThemeMode(mode);
                          },
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 58),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            backgroundColor:
                                selected ? p.primary : p.scaffoldBg,
                            foregroundColor:
                                selected ? Colors.white : p.textPrimary,
                            side: selected
                                ? BorderSide.none
                                : BorderSide(color: p.borderSubtle, width: 1.5),
                          ),
                          child: Text(
                            label,
                            style: const TextStyle(
                              fontSize: 17,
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
                Text(
                  'SOS Cancel Timer',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  settings.sosCountdownSeconds == 0
                      ? 'Opens SOS screen immediately (no countdown)'
                      : 'Gives you ${settings.sosCountdownSeconds} seconds to cancel',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [0, 3, 5, 10].map((sec) {
                    final selected = settings.sosCountdownSeconds == sec;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: sec == 10 ? 0 : 8),
                        child: FilledButton(
                          onPressed: () {
                            HapticFeedback.selectionClick();
                            repo.setSosCountdownSeconds(sec);
                          },
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 58),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            backgroundColor:
                                selected ? p.primary : p.scaffoldBg,
                            foregroundColor:
                                selected ? Colors.white : p.textPrimary,
                            side: selected
                                ? BorderSide.none
                                : BorderSide(color: p.borderSubtle, width: 1.5),
                          ),
                          child: Text(
                            '$sec sec',
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              fontSize: 17,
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
                  title: Text(
                    'Loud Siren on SOS',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    'Sounds alarm after countdown ends',
                    style: TextStyle(fontSize: 16, color: p.textSecondary),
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
                    backgroundColor: p.amberBg,
                    foregroundColor: p.amberText,
                    side: BorderSide(color: p.amberBorder, width: 2),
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
                Text(
                  'After SOS Timer Ends',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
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