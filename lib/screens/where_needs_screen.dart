import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/enums.dart';
import '../providers/prepare_emergency_provider.dart';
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

  @override
  void initState() {
    super.initState();
    final report = context.read<PrepareEmergencyProvider>().report;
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

  @override
  Widget build(BuildContext context) {
    final prep = context.watch<PrepareEmergencyProvider>();
    final report = prep.report;
    final barangays = MaramagAddressData.barangays;
    final selectedBarangay =
        barangays.contains(report.barangay) ? report.barangay : null;
    final puroks = selectedBarangay != null
        ? MaramagAddressData.puroksForBarangay(selectedBarangay)
        : <String>[];
    final selectedPurok =
        puroks.contains(report.purok) ? report.purok : null;

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'STEP 1 OF 2',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryBlue,
              ),
            ),
            Text('Where & Needs', style: TextStyle(fontSize: 18)),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
              child: Text('1/2',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(4),
          child: LinearProgressIndicator(value: 0.5),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Tell us what happened',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Text(
            'Choose what applies. Keep details short and clear.',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          const Text('Who needs help? *',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: WhoNeedsHelp.values.map((who) {
              return ChoiceChip(
                label: Text(who.label),
                selected: report.whoNeedsHelp == who,
                onSelected: (_) {
                  prep.setWhoNeedsHelp(who);
                  _personNameCtrl.text = prep.report.personName;
                },
              );
            }).toList(),
          ),
          if (report.whoNeedsHelp != WhoNeedsHelp.me) ...[
            const SizedBox(height: 10),
            TextField(
              controller: _personNameCtrl,
              onChanged: prep.setPersonName,
              decoration: const InputDecoration(
                labelText: 'Person Name (Optional)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            children: [
              const Expanded(
                child: Text('Where is the emergency? *',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ),
              TextButton(
                onPressed: () {
                  prep.setBarangay('');
                  prep.setPurok('');
                  _streetCtrl.clear();
                  _landmarkCtrl.clear();
                  prep.setStreet('');
                  prep.setLandmark('');
                },
                child: const Text("I'm not sure"),
              ),
            ],
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: selectedBarangay,
            decoration: const InputDecoration(
              labelText: 'Barangay',
              border: OutlineInputBorder(),
            ),
            items: barangays
                .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                .toList(),
            onChanged: (val) => prep.setBarangay(val ?? ''),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: selectedPurok,
            decoration: const InputDecoration(
              labelText: 'Purok (Optional)',
              border: OutlineInputBorder(),
            ),
            items: puroks
                .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                .toList(),
            onChanged: (val) => prep.setPurok(val ?? ''),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _streetCtrl,
            onChanged: prep.setStreet,
            decoration: const InputDecoration(
              labelText: 'Street / Household Details (Optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _landmarkCtrl,
            onChanged: prep.setLandmark,
            decoration: const InputDecoration(
              labelText: 'Nearest Landmark (Optional)',
              hintText: 'e.g., Near Barangay Chapel or Sari-Sari Store',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 18),
          const Text('What happened? *',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...IncidentType.values.map((type) {
            final selected = report.incidentType == type;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SectionCard(
                padding: EdgeInsets.zero,
                color: selected
                    ? AppColors.primaryBlueLight
                    : AppColors.surfaceWhite,
                borderColor:
                    selected ? AppColors.primaryBlue : AppColors.borderSubtle,
                child: RadioListTile<IncidentType>(
                  title: Text(
                    type.label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  value: type,
                  groupValue: report.incidentType,
                  onChanged: (val) {
                    if (val != null) prep.setIncidentType(val);
                  },
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          const Text('Assistance Needs (Select all that apply)',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: AssistanceNeed.values.map((need) {
              return FilterChip(
                label: Text(need.label),
                selected: report.assistanceNeeds.contains(need),
                onSelected: (_) => prep.toggleAssistanceNeed(need),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          const Text('Extra details (Optional)',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          TextField(
            controller: _extraCtrl,
            maxLength: 120,
            maxLines: 2,
            onChanged: prep.setExtraDetails,
            decoration: const InputDecoration(
              hintText: 'e.g., Uses crutches; needs safe transfer',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              if (widget.returnToReviewOnSave) {
                Navigator.of(context).pop();
              } else {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ReviewShareScreen()),
                );
              }
            },
            child: Text(widget.returnToReviewOnSave
                ? 'Save & Return to Review'
                : 'Review details  >'),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Saved only on this device',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}