import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/prepare_emergency_provider.dart';
import '../providers/sos_provider.dart';
import '../repository/safe_assist_repository.dart';
import '../services/communication_service.dart';
import '../theme/app_colors.dart';
import '../widgets/common_widgets.dart';
import 'sos_countdown_screen.dart';
import 'sos_ready_screen.dart';
import 'where_needs_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenContactsTab;

  const HomeScreen({super.key, required this.onOpenContactsTab});

  void _triggerSos(BuildContext context) {
    final sos = context.read<SosProvider>();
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
    final repo = context.watch<SafeAssistRepository>();
    final settings = repo.appSettings;
    final profile = repo.userProfile;
    final caregiver = settings.caregiverModeEnabled;
    final primaryContact =
        repo.emergencyContacts.where((c) => c.isPrimary).firstOrNull ??
            repo.emergencyContacts.firstOrNull;

    final profileSummaryParts = <String>[
      profile.mobilityProfile.displayName,
      settings.sirenEnabled ? 'Siren ON' : 'Siren OFF',
      if (profile.barangay.isNotEmpty) profile.barangay,
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.health_and_safety, color: Colors.white),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SafeAssist',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'HERE FOR EVERYONE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 8, color: Color(0xFF15803D)),
                    SizedBox(width: 6),
                    Text(
                      'Offline ready',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF166534),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Here for someone you love.',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Text(
            'Your safety. Your way.',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: caregiver
                  ? AppColors.caregiverBg
                  : AppColors.primaryBlueLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: caregiver
                    ? AppColors.caregiverBorder
                    : const Color(0xFFBFDBFE),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    caregiver
                        ? 'Caregiver mode: ON (Someone else)'
                        : 'Caregiver mode: OFF (Self)',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: caregiver
                          ? AppColors.caregiverText
                          : AppColors.primaryBlueDark,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => repo.setCaregiverModeEnabled(!caregiver),
                  child: const Text('Switch mode'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SectionCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.fullName.isNotEmpty
                      ? 'Your support, ${profile.fullName}'
                      : 'Your support, personalized',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  profileSummaryParts.join(' • '),
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Center(
            child: Text(
              'Need help right now?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Center(
            child: Text(
              'One clear action. Starts ${settings.sosCountdownSeconds}s countdown.',
              style:
                  const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: GestureDetector(
              onTap: () => _triggerSos(context),
              child: Container(
                width: 196,
                height: 196,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.sosRedHalo,
                ),
                padding: const EdgeInsets.all(16),
                child: Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.sosRed,
                  ),
                  child: const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'SOS',
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'PRESS FOR\nEMERGENCY HELP',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: () {
              context.read<PrepareEmergencyProvider>().resetFromProfile();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const WhereNeedsScreen()),
              );
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              backgroundColor: AppColors.surfaceWhite,
            ),
            child: const Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prepare Emergency Details  →',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBlueDark,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        "Fill out 4 W's form or report for someone else",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.normal,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Emergency Contacts (Quick Access)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickContactCard(
                  title: 'MDRRMO',
                  subtitle: settings.mdrrmoHotline,
                  icon: Icons.call,
                  onTap: () async {
                    final res = await CommunicationService.openDialer(
                        settings.mdrrmoHotline);
                    if (context.mounted) showActionSnackBar(context, res);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickContactCard(
                  title: 'Official Page',
                  subtitle: 'Messenger',
                  icon: Icons.chat_bubble_outline,
                  onTap: onOpenContactsTab,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _QuickContactCard(
                  title: 'Trusted',
                  subtitle: primaryContact?.name ?? 'Family / BHW',
                  icon: Icons.people_outline,
                  onTap: () async {
                    if (primaryContact != null) {
                      final res = await CommunicationService.openDialer(
                          primaryContact.phoneNumber);
                      if (context.mounted) showActionSnackBar(context, res);
                    } else {
                      onOpenContactsTab();
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const SectionCard(
            padding: EdgeInsets.all(14),
            color: Color(0xFFF1F5F9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Saved only on this device',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 2),
                Text(
                  'Nothing is sent automatically. You confirm Call or Send.',
                  style:
                      TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickContactCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickContactCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderSubtle),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primaryBlue, size: 22),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style:
                  const TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}