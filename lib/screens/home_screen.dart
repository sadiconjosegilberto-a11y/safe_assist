import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/app_settings.dart';
import '../providers/prepare_emergency_provider.dart';
import '../providers/sos_provider.dart';
import '../repository/safe_assist_repository.dart';
import '../services/communication_service.dart';
import '../theme/app_colors.dart';
import '../utils/emergency_message_formatter.dart';
import '../widgets/common_widgets.dart';
import 'sos_countdown_screen.dart';
import 'sos_ready_screen.dart';
import 'where_needs_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenContactsTab;

  const HomeScreen({super.key, required this.onOpenContactsTab});

  void _triggerSos(BuildContext context) {
    HapticFeedback.heavyImpact();
    final sos = context.read<SosProvider>();
    final countdownSec =
        context.read<SafeAssistRepository>().appSettings.sosCountdownSeconds;

    if (countdownSec <= 0) {
      sos.startCountdown(onFinished: () {});
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const SosReadyScreen()),
      );
      return;
    }

    sos.startCountdown(
      onFinished: () {
        if (!context.mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const SosReadyScreen()),
        );
      },
    );
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SosCountdownScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final repo = context.watch<SafeAssistRepository>();
    final settings = repo.appSettings;
    final profile = repo.userProfile;
    final caregiver = settings.caregiverModeEnabled;
    final primaryContact =
        repo.emergencyContacts.where((c) => c.isPrimary).firstOrNull ??
            repo.emergencyContacts.firstOrNull;
    final hasTrustedContact = primaryContact != null &&
        primaryContact.phoneNumber.trim().isNotEmpty;

    final savedPlace = profile.barangay.isNotEmpty
        ? '${profile.barangay}${profile.purok.isNotEmpty ? ', ${profile.purok}' : ''}'
        : 'No saved address';

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight:
                    (constraints.maxHeight - 28).clamp(0, double.infinity),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top section: Header + Mode Selector
                  Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: p.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.health_and_safety_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'SafeAssist',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: p.textPrimary,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: p.offlineBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: p.offlineBorder,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 10,
                                  color: p.offlineText,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Offline',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: p.offlineText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: p.cardBg,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: p.borderSubtle,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _ModePill(
                                label: 'For Myself',
                                selected: !caregiver,
                                onTap: () => repo.setCaregiverModeEnabled(false),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _ModePill(
                                label: 'Someone Else',
                                selected: caregiver,
                                onTap: () => repo.setCaregiverModeEnabled(true),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            size: 18,
                            color: p.primaryDark,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              caregiver ? 'Using current GPS' : savedPlace,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: p.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Center Hero: Oversized High-Contrast SOS Button
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Column(
                      children: [
                        Semantics(
                          button: true,
                          label: 'SOS Emergency Help',
                          child: GestureDetector(
                            onTap: () => _triggerSos(context),
                            child: Container(
                              width: 204,
                              height: 204,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: p.sosRedHalo,
                              ),
                              padding: const EdgeInsets.all(15),
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: p.sosRed,
                                  boxShadow: [
                                    BoxShadow(
                                      color: p.sosRed.withValues(alpha: 0.35),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'SOS',
                                      style: TextStyle(
                                        fontSize: 48,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white,
                                        height: 1.0,
                                      ),
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      'TAP FOR HELP',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.6,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          settings.sosCountdownSeconds == 0 ? 'Instant SOS (0s timer)' : '${settings.sosCountdownSeconds}s cancel timer',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: p.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Bottom Section: Prepare Report + 3 Quick-Access Cards
                  Column(
                    children: [
                      FilledButton.icon(
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          context
                              .read<PrepareEmergencyProvider>()
                              .resetFromProfile();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const WhereNeedsScreen(),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(double.infinity, 60),
                        ),
                        icon: const Icon(Icons.edit_note_rounded, size: 28),
                        label: const Text('Prepare Report'),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _QuickAccessCard(
                              title: 'MDRRMO',
                              subtitle: 'Call Hotline',
                              icon: Icons.call_rounded,
                              accentColor: p.primaryDark,
                              onTap: () async {
                                HapticFeedback.selectionClick();
                                final res =
                                    await CommunicationService.openDialer(
                                  settings.mdrrmoHotline,
                                );
                                if (context.mounted) {
                                  showActionSnackBar(context, res);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _QuickAccessCard(
                              title: 'Messenger',
                              subtitle: 'MDRRMO Chat',
                              icon: Icons.chat_bubble_rounded,
                              accentColor: p.messengerAccent,
                              onTap: () async {
                                HapticFeedback.selectionClick();
                                final sosDraft = EmergencyMessageFormatter
                                    .formatSosMessage(
                                  profile: profile,
                                  caregiverMode: caregiver,
                                  locationResult: const LocationUnavailable(''),
                                  includeGps: false,
                                );
                                final res = await CommunicationService
                                    .openMdrrmoMessenger(
                                  prefillMessage: sosDraft,
                                );
                                if (context.mounted) {
                                  showActionSnackBar(
                                    context,
                                    res,
                                    successMessage:
                                        'Opened Messenger (SOS copied to paste).',
                                  );
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _QuickAccessCard(
                              title: 'Trusted',
                              subtitle: hasTrustedContact
                                  ? primaryContact.name
                                  : 'Not assigned',
                              icon: Icons.people_rounded,
                              accentColor: hasTrustedContact
                                  ? p.trustedAccent
                                  : p.textMuted,
                              onTap: () async {
                                if (!hasTrustedContact) {
                                  HapticFeedback.heavyImpact();
                                  showActionSnackBar(
                                    context,
                                    const ActionError(
                                      'No trusted contact assigned.',
                                    ),
                                  );
                                  return;
                                }
                                HapticFeedback.selectionClick();
                                final res =
                                    await CommunicationService.openDialer(
                                  primaryContact.phoneNumber,
                                );
                                if (context.mounted) {
                                  showActionSnackBar(context, res);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Material(
      color: selected ? p.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 48,
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : p.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final VoidCallback onTap;

  const _QuickAccessCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Material(
      color: p.cardBg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 88),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.borderSubtle, width: 1.5),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: accentColor, size: 28),
              const SizedBox(height: 6),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: p.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}