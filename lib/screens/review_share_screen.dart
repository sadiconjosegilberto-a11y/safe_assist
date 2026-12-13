import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/app_settings.dart';
import '../models/enums.dart';
import '../providers/prepare_emergency_provider.dart';
import '../repository/safe_assist_repository.dart';
import '../services/communication_service.dart';
import '../theme/app_colors.dart';
import '../utils/date_time_utils.dart';
import '../widgets/common_widgets.dart';
import 'where_needs_screen.dart';

class ReviewShareScreen extends StatefulWidget {
  const ReviewShareScreen({super.key});

  @override
  State<ReviewShareScreen> createState() => _ReviewShareScreenState();
}

class _ReviewShareScreenState extends State<ReviewShareScreen> {
  int _lastHandledGpsErrorId = 0;

  @override
  void initState() {
    super.initState();
    _lastHandledGpsErrorId =
        context.read<PrepareEmergencyProvider>().gpsErrorEventId;
  }

  Future<void> _editTimestamp(
    BuildContext context,
    PrepareEmergencyProvider prep,
  ) async {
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
    final p = AppPalette.of(context);
    final prep = context.watch<PrepareEmergencyProvider>();
    final repo = context.watch<SafeAssistRepository>();
    final report = prep.report;
    final profile = repo.userProfile;

    if (prep.gpsErrorEventId != _lastHandledGpsErrorId) {
      _lastHandledGpsErrorId = prep.gpsErrorEventId;
      final loc = prep.locationResult;
      if (loc is LocationUnavailable) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            showActionSnackBar(context, ActionError(loc.reason));
          }
        });
      }
    }

    final whoText = report.whoNeedsHelp == WhoNeedsHelp.me
        ? (profile.fullName.isNotEmpty ? 'Me (${profile.fullName})' : 'Me')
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
        whereParts.isEmpty ? 'Not specified' : whereParts.join(', ');

    final loc = prep.locationResult;
    final gpsText = (prep.includeGps && loc is LocationAvailable)
        ? loc.toCompactText()
        : 'Off';

    final needsText = report.assistanceNeeds.isEmpty
        ? 'None selected'
        : report.assistanceNeeds.map((e) => e.label).join(', ');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Report (2/2)'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(5),
          child: LinearProgressIndicator(value: 1.0, minHeight: 5),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
        children: [
          const NotSentWarningBanner(
            description: 'Not sent yet. Copy or Call below to share.',
          ),
          const SizedBox(height: 16),
          GpsToggleCard(
            includeGps: prep.includeGps,
            locationResult: prep.locationResult,
            onToggle: prep.toggleIncludeGps,
            onRetry: prep.refreshLocation,
          ),
          const SizedBox(height: 16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Report Summary',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const WhereNeedsScreen(
                              returnToReviewOnSave: true,
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(100, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      icon: const Icon(Icons.edit_rounded, size: 20),
                      label: const Text('Edit'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _SummaryRow(label: 'Who', value: whoText),
                const Divider(height: 20),
                _SummaryRow(label: 'Where', value: whereText),
                const Divider(height: 20),
                _SummaryRow(label: 'GPS', value: gpsText),
                const Divider(height: 20),
                _SummaryRow(label: 'What', value: report.incidentType.label),
                const Divider(height: 20),
                InkWell(
                  onTap: () => _editTimestamp(context, prep),
                  child: _SummaryRow(
                    label: 'When (Tap)',
                    value: DateTimeUtils.formatTimestamp(
                      report.occurredAtMillis,
                    ),
                  ),
                ),
                const Divider(height: 20),
                _SummaryRow(label: 'Needs', value: needsText),
                if (report.extraDetails.trim().isNotEmpty) ...[
                  const Divider(height: 20),
                  _SummaryRow(label: 'Notes', value: report.extraDetails),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () async {
              HapticFeedback.selectionClick();
              final res = await prep.copyReportText();
              if (context.mounted) {
                showActionSnackBar(
                  context,
                  res,
                  successMessage: 'Copied. Paste into SMS or Messenger.',
                );
              }
            },
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 64),
            ),
            icon: const Icon(Icons.copy_rounded, size: 26),
            label: const Text('Copy Report Text'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () async {
              HapticFeedback.selectionClick();
              final res = await prep.callMdrrmo();
              if (context.mounted) {
                showActionSnackBar(
                  context,
                  res,
                  successMessage: 'Opened Phone dialer.',
                );
              }
            },
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 62),
            ),
            icon: Icon(
              Icons.call_rounded,
              size: 26,
              color: p.primaryDark,
            ),
            label: Text('Call MDRRMO (${repo.appSettings.mdrrmoHotline})'),
          ),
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
    final p = AppPalette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: p.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: p.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}