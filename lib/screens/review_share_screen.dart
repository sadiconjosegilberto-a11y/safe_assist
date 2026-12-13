import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/enums.dart';
import '../providers/prepare_emergency_provider.dart';
import '../repository/safe_assist_repository.dart';
import '../theme/app_colors.dart';
import '../utils/date_time_utils.dart';
import '../widgets/common_widgets.dart';
import 'where_needs_screen.dart';

class ReviewShareScreen extends StatelessWidget {
  const ReviewShareScreen({super.key});

  Future<void> _editTimestamp(
      BuildContext context, PrepareEmergencyProvider prep) async {
    final current =
        DateTime.fromMillisecondsSinceEpoch(prep.report.occurredAtMillis);
    final date = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (date == null || !context.mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null) return;
    final combined =
        DateTime(date.year, date.month, date.day, time.hour, time.minute);
    prep.setOccurredAtMillis(combined.millisecondsSinceEpoch);
  }

  @override
  Widget build(BuildContext context) {
    final prep = context.watch<PrepareEmergencyProvider>();
    final repo = context.watch<SafeAssistRepository>();
    final report = prep.report;
    final profile = repo.userProfile;

    final whoText = report.whoNeedsHelp == WhoNeedsHelp.me
        ? (profile.fullName.isNotEmpty
            ? 'Me (${profile.fullName})'
            : 'Me (Saved Profile)')
        : (report.personName.isNotEmpty
            ? '${report.whoNeedsHelp.label} (${report.personName})'
            : report.whoNeedsHelp.label);

    final whereParts = <String>[
      if (report.barangay.isNotEmpty) report.barangay,
      if (report.purok.isNotEmpty) report.purok,
      if (report.street.isNotEmpty) report.street,
      if (report.landmark.isNotEmpty) 'Near ${report.landmark}',
    ];
    final whereText =
        whereParts.isEmpty ? 'Unknown / Not specified' : whereParts.join(', ');

    final needsText = report.assistanceNeeds.isEmpty
        ? 'Not specified'
        : report.assistanceNeeds.map((e) => e.label).join(', ');

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'STEP 2 OF 2',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryBlue,
              ),
            ),
            Text('Review & Share', style: TextStyle(fontSize: 18)),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: Text('2/2',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(4),
          child: LinearProgressIndicator(value: 1.0),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const NotSentWarningBanner(
            description:
                'This is only a prepared summary. You decide how and when to share it.',
          ),
          const SizedBox(height: 14),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'EMERGENCY SUMMARY',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.7,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                          Text(
                            'Check the details',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const WhereNeedsScreen(
                                returnToReviewOnSave: true),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(88, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      icon: const Icon(Icons.edit, size: 16),
                      label: const Text('Edit'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _SummaryRow(label: 'Who', value: whoText),
                const Divider(),
                _SummaryRow(label: 'Where', value: whereText),
                const Divider(),
                _SummaryRow(label: 'What', value: report.incidentType.label),
                const Divider(),
                InkWell(
                  onTap: () => _editTimestamp(context, prep),
                  child: _SummaryRow(
                    label: 'When (Tap to edit)',
                    value: DateTimeUtils.formatTimestamp(
                        report.occurredAtMillis),
                  ),
                ),
                const Divider(),
                _SummaryRow(label: 'Assistance Needs', value: needsText),
                if (report.extraDetails.trim().isNotEmpty) ...[
                  const Divider(),
                  _SummaryRow(
                      label: 'Extra Details', value: report.extraDetails),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            children: [
              Icon(Icons.shield_outlined,
                  size: 18, color: AppColors.textSecondary),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your details remain on this device unless you copy or share them yourself.',
                  style:
                      TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () async {
              final res = await prep.copyReportText();
              if (context.mounted) {
                showActionSnackBar(
                  context,
                  res,
                  successMessage:
                      'Emergency summary copied. Paste into SMS or Messenger.',
                );
              }
            },
            child: const Text('Copy Text (For SMS / Messenger)'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () async {
              final res = await prep.callMdrrmo();
              if (context.mounted) {
                showActionSnackBar(context, res,
                    successMessage: 'Opened Phone dialer.');
              }
            },
            style: OutlinedButton.styleFrom(
                backgroundColor: AppColors.surfaceWhite),
            child: Text('Call MDRRMO (${repo.appSettings.mdrrmoHotline})'),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              'Verified local hotline • Source: MDRRMO Maramag Advisory',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textSecondary),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}