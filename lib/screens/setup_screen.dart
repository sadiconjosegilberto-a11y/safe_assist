import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/enums.dart';
import '../models/user_profile.dart';
import '../repository/safe_assist_repository.dart';
import '../services/communication_service.dart';
import '../theme/app_colors.dart';
import '../utils/maramag_address_data.dart';
import '../widgets/common_widgets.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _landmarkCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String _barangay = MaramagAddressData.barangays.first;
  String _purok = 'Purok 1';
  MobilityProfile _mobility = MobilityProfile.general;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _streetCtrl.dispose();
    _landmarkCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _completeSetup({bool skip = false}) async {
    HapticFeedback.selectionClick();
    setState(() => _saving = true);
    final repo = context.read<SafeAssistRepository>();
    if (!skip) {
      await repo.saveUserProfile(
        UserProfile(
          fullName: _nameCtrl.text.trim(),
          contactNumber: _phoneCtrl.text.trim(),
          barangay: _barangay,
          purok: _purok,
          streetOrHousehold: _streetCtrl.text.trim(),
          landmark: _landmarkCtrl.text.trim(),
          mobilityProfile: _mobility,
          assistanceNotes: _notesCtrl.text.trim(),
        ),
      );
    }
    await repo.setHasCompletedSetup(true);
    if (skip && mounted) {
      showActionSnackBar(
        context,
        const ActionSuccess(),
        successMessage:
            'Setup skipped. You can update your info anytime in My Info.',
      );
    }
  }

  String _mobilitySubtitle(MobilityProfile m) {
    switch (m) {
      case MobilityProfile.mobility:
        return 'Wheelchair, cane, crutches (auto siren)';
      case MobilityProfile.senior:
        return 'Senior citizen or health condition';
      case MobilityProfile.general:
        return 'No mobility assistance needed';
      case MobilityProfile.other:
        return 'Vision, hearing, or other need';
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final puroks = MaramagAddressData.puroksForBarangay(_barangay);
    if (!puroks.contains(_purok)) _purok = puroks.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Info Setup'),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => _completeSetup(skip: true),
            style: TextButton.styleFrom(
              minimumSize: const Size(76, 52),
              textStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            child: const Text('Skip'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          Text(
            'Saved on this phone only. Used to auto-fill SOS messages.',
            style: TextStyle(fontSize: 17, color: p.textSecondary),
          ),
          const SizedBox(height: 16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Name & Phone',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _nameCtrl,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(
                    labelText: 'Mobile Number',
                    hintText: '0917-123-4567',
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
                  'Home Address',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  dropdownColor: p.cardBg,
                  initialValue: _barangay,
                  style: TextStyle(
                    fontSize: 18,
                    color: p.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: const InputDecoration(labelText: 'Barangay'),
                  items: MaramagAddressData.barangays
                      .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _barangay = val);
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  key: ValueKey(_purok),
                  dropdownColor: p.cardBg,
                  initialValue: _purok,
                  style: TextStyle(
                    fontSize: 18,
                    color: p.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: const InputDecoration(labelText: 'Purok'),
                  items: puroks
                      .map((item) =>
                          DropdownMenuItem(value: item, child: Text(item)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _purok = val);
                  },
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _streetCtrl,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(
                    labelText: 'Street / House',
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _landmarkCtrl,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(
                    labelText: 'Nearest Landmark',
                    hintText: 'e.g. Near Barangay Chapel',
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
                  'Support Needed',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                ...MobilityProfile.values.map(
                  (profile) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SelectableOptionCard(
                      title: profile.displayName,
                      subtitle: _mobilitySubtitle(profile),
                      selected: _mobility == profile,
                      onTap: () => setState(() => _mobility = profile),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _notesCtrl,
                  maxLength: 120,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(
                    labelText: 'Special Notes (Optional)',
                    hintText: 'e.g. Uses wheelchair, hard of hearing',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : () => _completeSetup(skip: false),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 64),
            ),
            child: Text(_saving ? 'Saving...' : 'Save & Continue'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _saving ? null : () => _completeSetup(skip: true),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 56),
            ),
            child: const Text('Skip for Now'),
          ),
        ],
      ),
    );
  }
}