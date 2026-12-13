import '../services/communication_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/enums.dart';
import '../models/user_profile.dart';
import '../repository/safe_assist_repository.dart';
import '../theme/app_colors.dart';
import '../utils/maramag_address_data.dart';
import '../widgets/common_widgets.dart';

class ProfileScreen extends StatefulWidget {
  final bool isInitialSetup;

  const ProfileScreen({this.isInitialSetup = false, super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _skipInitialSetup() async {
    HapticFeedback.selectionClick();
    final repo = context.read<SafeAssistRepository>();
    await repo.saveUserProfile(repo.userProfile);
    if (mounted) {
      showActionSnackBar(
        context,
        const ActionSuccess(),
        successMessage: 'Setup skipped. You can update your info anytime in Profile.',
      );
    }
  }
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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Saved on this phone.',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final puroks = MaramagAddressData.puroksForBarangay(_barangay);
    if (!puroks.contains(_purok)) _purok = puroks.first;

    return Scaffold(
      appBar: AppBar(
        actions: [
          if (widget.isInitialSetup)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(
                onPressed: _skipInitialSetup,
                style: TextButton.styleFrom(
                  minimumSize: const Size(76, 48),
                ),
                child: Text('Skip'),
              ),
            ),
        ],title: Text('My Info')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Name & Phone',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 14),
                TextField(
                  controller: _nameCtrl,
                  style: TextStyle(fontSize: 18),
                  decoration: InputDecoration(labelText: 'Full Name'),
                ),
                SizedBox(height: 14),
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  style: TextStyle(fontSize: 18),
                  decoration: InputDecoration(labelText: 'Mobile Number'),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Home Address',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 14),
                DropdownButtonFormField<String>(
            dropdownColor: p.cardBg,
                  value: _barangay,
                  style: TextStyle(
                    fontSize: 18,
                    color: p.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(labelText: 'Barangay'),
                  items: MaramagAddressData.barangays
                      .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _barangay = val);
                  },
                ),
                SizedBox(height: 14),
                DropdownButtonFormField<String>(
            dropdownColor: p.cardBg,
                  value: _purok,
                  style: TextStyle(
                    fontSize: 18,
                    color: p.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(labelText: 'Purok'),
                  items: puroks
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _purok = val);
                  },
                ),
                SizedBox(height: 14),
                TextField(
                  controller: _streetCtrl,
                  style: TextStyle(fontSize: 18),
                  decoration:
                      InputDecoration(labelText: 'Street / House'),
                ),
                SizedBox(height: 14),
                TextField(
                  controller: _landmarkCtrl,
                  style: TextStyle(fontSize: 18),
                  decoration:
                      InputDecoration(labelText: 'Nearest Landmark'),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Support Needed',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 12),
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
                SizedBox(height: 6),
                TextField(
                  controller: _notesCtrl,
                  maxLength: 120,
                  style: TextStyle(fontSize: 18),
                  decoration: InputDecoration(
                    labelText: 'Special Notes (Optional)',
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 20),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 64),
            ),
            child: Text('Save Info'),
          ),
          if (widget.isInitialSetup) ...[
            SizedBox(height: 12),
            OutlinedButton(
              onPressed: _skipInitialSetup,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
              ),
              child: Text('Skip for Now'),
            ),
          ],
        ],
      ),
    );
  }
}