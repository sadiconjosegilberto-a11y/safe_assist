import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/enums.dart';
import '../models/user_profile.dart';
import '../repository/safe_assist_repository.dart';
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
  }

  @override
  Widget build(BuildContext context) {
    final puroks = MaramagAddressData.puroksForBarangay(_barangay);
    if (!puroks.contains(_purok)) _purok = puroks.first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SafeAssist Quick Setup'),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => _completeSetup(skip: true),
            child: const Text('Skip'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Set up your local offline profile',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Your details stay on this device and auto-fill SOS messages and emergency forms so you do not have to type during a crisis.',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Personal Details',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full Name (Optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Callback Mobile Number (Optional)',
                    hintText: 'e.g., 0917-123-4567',
                    border: OutlineInputBorder(),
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
                const Text('Home Location in Maramag',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _barangay,
                  decoration: const InputDecoration(
                    labelText: 'Barangay',
                    border: OutlineInputBorder(),
                  ),
                  items: MaramagAddressData.barangays
                      .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _barangay = val);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _purok,
                  decoration: const InputDecoration(
                    labelText: 'Purok',
                    border: OutlineInputBorder(),
                  ),
                  items: puroks
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _purok = val);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _streetCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Street / House Description (Optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _landmarkCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nearest Landmark (e.g., Barangay Chapel)',
                    border: OutlineInputBorder(),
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
                const Text('Mobility & Support Profile',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                const Text(
                  'Mobility support auto-enables the SOS audio siren (adjustable in Settings).',
                  style:
                      TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 8),
                ...MobilityProfile.values.map(
                  (profile) => RadioListTile<MobilityProfile>(
                    contentPadding: EdgeInsets.zero,
                    title: Text(profile.displayName),
                    value: profile,
                    groupValue: _mobility,
                    onChanged: (val) {
                      if (val != null) setState(() => _mobility = val);
                    },
                  ),
                ),
                TextField(
                  controller: _notesCtrl,
                  maxLength: 120,
                  decoration: const InputDecoration(
                    labelText: 'Safe-Handling / Assistance Notes (Optional)',
                    hintText: 'e.g., Uses crutches; needs safe transfer',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : () => _completeSetup(skip: false),
            child: Text(_saving ? 'Saving...' : 'Save & Open SafeAssist'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}