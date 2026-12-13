import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/app_settings.dart';
import '../models/enums.dart';
import '../providers/prepare_emergency_provider.dart';
import '../services/communication_service.dart';
import '../theme/app_colors.dart';
import '../utils/maramag_address_data.dart';
import '../widgets/common_widgets.dart';
import 'review_share_screen.dart';

class WhereNeedsScreen extends StatefulWidget {
  final bool returnToReviewOnSave;

  const WhereNeedsScreen({super.key, this.returnToReviewOnSave = false});

  @override
  State<WhereNeedsScreen> createState() => _WhereNeedsScreenState();
}

class _WhereNeedsScreenState extends State<WhereNeedsScreen> {
  late final TextEditingController _personNameCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _landmarkCtrl;
  late final TextEditingController _extraCtrl;
  int _lastHandledGpsErrorId = 0;

  @override
  void initState() {
    super.initState();
    final prep = context.read<PrepareEmergencyProvider>();
    final report = prep.report;
    _lastHandledGpsErrorId = prep.gpsErrorEventId;
    _personNameCtrl = TextEditingController(text: report.personName);
    _streetCtrl = TextEditingController(text: report.street);
    _landmarkCtrl = TextEditingController(text: report.landmark);
    _extraCtrl = TextEditingController(text: report.extraDetails);
  }

  @override
  void dispose() {
    _personNameCtrl.dispose();
    _streetCtrl.dispose();
    _landmarkCtrl.dispose();
    _extraCtrl.dispose();
    super.dispose();
  }

  void _syncControllersFromReport(PrepareEmergencyProvider prep) {
    _personNameCtrl.text = prep.report.personName;
    _streetCtrl.text = prep.report.street;
    _landmarkCtrl.text = prep.report.landmark;
    _extraCtrl.text = prep.report.extraDetails;
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final prep = context.watch<PrepareEmergencyProvider>();
    final report = prep.report;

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

    final barangays = MaramagAddressData.barangays;
    final selectedBarangay =
        barangays.contains(report.barangay) ? report.barangay : null;
    final puroks = selectedBarangay != null
        ? MaramagAddressData.puroksForBarangay(selectedBarangay)
        : <String>[];
    final selectedPurok = puroks.contains(report.purok) ? report.purok : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Prepare Report (1/2)'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(5),
          child: LinearProgressIndicator(value: 0.5, minHeight: 5),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
        children: [
          Text(
            '1. Who needs help?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...WhoNeedsHelp.values.map(
            (who) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SelectableOptionCard(
                title: who.label,
                selected: report.whoNeedsHelp == who,
                onTap: () {
                  prep.setWhoNeedsHelp(who);
                  _syncControllersFromReport(prep);
                },
              ),
            ),
          ),
          if (report.whoNeedsHelp != WhoNeedsHelp.me) ...[
            const SizedBox(height: 4),
            TextField(
              controller: _personNameCtrl,
              onChanged: prep.setPersonName,
              style: TextStyle(fontSize: 18, color: p.textPrimary),
              decoration: const InputDecoration(
                labelText: 'Person Name (Optional)',
              ),
            ),
          ],

          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  '2. Where?',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  prep.setBarangay('');
                  prep.setPurok('');
                  _streetCtrl.clear();
                  _landmarkCtrl.clear();
                  prep.setStreet('');
                  prep.setLandmark('');
                },
                style: TextButton.styleFrom(
                  minimumSize: const Size(110, 48),
                  textStyle: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: const Text('Clear Place'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GpsToggleCard(
            includeGps: prep.includeGps,
            locationResult: prep.locationResult,
            onToggle: prep.toggleIncludeGps,
            onRetry: prep.refreshLocation,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: selectedBarangay,
            dropdownColor: p.cardBg,
            style: TextStyle(
              fontSize: 18,
              color: p.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            decoration: const InputDecoration(labelText: 'Barangay'),
            items: barangays
                .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                .toList(),
            onChanged: (val) => prep.setBarangay(val ?? ''),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey(selectedPurok),
            initialValue: selectedPurok,
            dropdownColor: p.cardBg,
            style: TextStyle(
              fontSize: 18,
              color: p.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            decoration: const InputDecoration(labelText: 'Purok'),
            items: puroks
                .map((purok) => DropdownMenuItem(value: purok, child: Text(purok)))
                .toList(),
            onChanged: (val) => prep.setPurok(val ?? ''),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _streetCtrl,
            onChanged: prep.setStreet,
            style: TextStyle(fontSize: 18, color: p.textPrimary),
            decoration: const InputDecoration(labelText: 'Street / House'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _landmarkCtrl,
            onChanged: prep.setLandmark,
            style: TextStyle(fontSize: 18, color: p.textPrimary),
            decoration: const InputDecoration(labelText: 'Nearest Landmark'),
          ),

          const SizedBox(height: 22),
          Text(
            '3. What happened?',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...IncidentType.values.map(
            (type) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SelectableOptionCard(
                title: type.label,
                selected: report.incidentType == type,
                onTap: () => prep.setIncidentType(type),
              ),
            ),
          ),

          const SizedBox(height: 20),
          Text(
            '4. Help needed',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...AssistanceNeed.values.map(
            (need) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SelectableOptionCard(
                title: need.label,
                selected: report.assistanceNeeds.contains(need),
                onTap: () => prep.toggleAssistanceNeed(need),
              ),
            ),
          ),

          const SizedBox(height: 16),
          TextField(
            controller: _extraCtrl,
            maxLength: 120,
            maxLines: 2,
            onChanged: prep.setExtraDetails,
            style: TextStyle(fontSize: 18, color: p.textPrimary),
            decoration: const InputDecoration(
              labelText: 'Extra Notes (Optional)',
              hintText: 'e.g. Uses wheelchair',
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              HapticFeedback.selectionClick();
              if (widget.returnToReviewOnSave) {
                Navigator.of(context).pop();
              } else {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ReviewShareScreen()),
                );
              }
            },
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 64),
            ),
            child: Text(
              widget.returnToReviewOnSave ? 'Save Changes' : 'Next: Review',
            ),
          ),
        ],
      ),
    );
  }
}