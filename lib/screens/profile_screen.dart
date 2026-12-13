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
    final profile = context.read<SafeAssistRepository>().userProfile;
    _nameCtrl = TextEditingController(text: profile.fullName);
    _phoneCtrl = TextEditingController(text: profile.contactNumber);
    _streetCtrl = TextEditingController(text: profile.streetOrHousehold);
    _landmarkCtrl = TextEditingController(text: profile.landmark);
    _notesCtrl = TextEditingController(text: profile.assistanceNotes);
    _barangay = MaramagAddressData.barangays.contains(profile.barangay)
        ? profile.barangay
        : MaramagAddressData.barangays.first;
    final puroks = MaramagAddressData.puroksForBarangay(_barangay);
    _purok = puroks.contains(profile.purok) ? profile.purok : puroks.first;
    _mobility = profile.mobilityProfile;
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

  String _mobilitySubtitle(MobilityProfile m) {
    switch (m) {
      case MobilityProfile.mobility:
        return 'Wheelchair, cane, crutches';
      case MobilityProfile.senior:
        return 'Senior citizen or health condition';
      case MobilityProfile.general:
        return 'No mobility assistance needed';
      case MobilityProfile.other:
        return 'Vision, hearing, or other need';
    }
  }

  Future<void> _save() async {
    HapticFeedback.selectionClick();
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
    showActionSnackBar(
      context,
      const ActionSuccess(),
      successMessage: 'Saved on this phone.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final puroks = MaramagAddressData.puroksForBarangay(_barangay);
    if (!puroks.contains(_purok)) _purok = puroks.first;

    return Scaffold(
      appBar: AppBar(title: const Text('My Info')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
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
                  decoration: const InputDecoration(labelText: 'Mobile Number'),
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
                  decoration:
                      const InputDecoration(labelText: 'Street / House'),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _landmarkCtrl,
                  style: const TextStyle(fontSize: 18),
                  decoration:
                      const InputDecoration(labelText: 'Nearest Landmark'),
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
                  (m) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SelectableOptionCard(
                      title: m.displayName,
                      subtitle: _mobilitySubtitle(m),
                      selected: _mobility == m,
                      onTap: () => setState(() => _mobility = m),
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
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 64),
            ),
            child: const Text('Save Info'),
          ),
        ],
      ),
    );
  }
}