import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/enums.dart';
import '../models/user_profile.dart';
import '../repository/safe_assist_repository.dart';
import '../theme/app_colors.dart';
import '../utils/maramag_address_data.dart';
import '../widgets/common_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _landmarkCtrl;
  late final TextEditingController _notesCtrl;

  late String _barangay;
  late String _purok;
  late MobilityProfile _mobility;

  @override
  void initState() {
    super.initState();
    final p = context.read<SafeAssistRepository>().userProfile;
    _nameCtrl = TextEditingController(text: p.fullName);
    _phoneCtrl = TextEditingController(text: p.contactNumber);
    _streetCtrl = TextEditingController(text: p.streetOrHousehold);
    _landmarkCtrl = TextEditingController(text: p.landmark);
    _notesCtrl = TextEditingController(text: p.assistanceNotes);
    _barangay = MaramagAddressData.barangays.contains(p.barangay)
        ? p.barangay
        : MaramagAddressData.barangays.first;
    final puroks = MaramagAddressData.puroksForBarangay(_barangay);
    _purok = puroks.contains(p.purok) ? p.purok : puroks.first;
    _mobility = p.mobilityProfile;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _streetCtrl.dispose();
    _landmarkCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await context.read<SafeAssistRepository>().saveUserProfile(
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
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile saved locally on this device.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final puroks = MaramagAddressData.puroksForBarangay(_barangay);
    if (!puroks.contains(_purok)) _purok = puroks.first;

    return Scaffold(
      appBar: AppBar(title: const Text('My Saved Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Identity & Callback',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Callback Mobile Number',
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
                const Text('Maramag Home Address & Landmarks',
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
                    labelText: 'Street / House Description',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _landmarkCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nearest Landmark',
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
                const Text('Mobility & Assistance Needs',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...MobilityProfile.values.map(
                  (m) => RadioListTile<MobilityProfile>(
                    contentPadding: EdgeInsets.zero,
                    title: Text(m.displayName),
                    value: m,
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
                    labelText: 'Assistance / Safe-Handling Notes',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _save,
            child: const Text('Save Profile'),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Stored locally on this device only.',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}