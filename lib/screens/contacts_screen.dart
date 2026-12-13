import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/emergency_contact.dart';
import '../repository/safe_assist_repository.dart';
import '../services/communication_service.dart';
import '../theme/app_colors.dart';
import '../widgets/common_widgets.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  Future<void> _showContactDialog(BuildContext context,
      {EmergencyContact? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final roleCtrl =
        TextEditingController(text: existing?.relationshipOrRole ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phoneNumber ?? '');
    bool isPrimary = existing?.isPrimary ?? false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Add Trusted Contact' : 'Edit Contact'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Name *'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: roleCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Role / Relationship (e.g., Family, BHW)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration:
                      const InputDecoration(labelText: 'Phone Number *'),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Primary SOS SMS recipient'),
                  value: isPrimary,
                  onChanged: (val) => setState(() => isPrimary = val ?? false),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty ||
                    phoneCtrl.text.trim().isEmpty) {
                  return;
                }
                final repo = context.read<SafeAssistRepository>();
                await repo.addOrUpdateContact(
                  EmergencyContact(
                    id: existing?.id,
                    name: nameCtrl.text.trim(),
                    relationshipOrRole: roleCtrl.text.trim().isEmpty
                        ? 'Trusted Contact'
                        : roleCtrl.text.trim(),
                    phoneNumber: phoneCtrl.text.trim(),
                    isPrimary: isPrimary,
                  ),
                );
                if (isPrimary) {
                  final saved = repo.emergencyContacts.firstWhere(
                    (c) =>
                        c.name == nameCtrl.text.trim() &&
                        c.phoneNumber == phoneCtrl.text.trim(),
                  );
                  if (saved.id != null) {
                    await repo.pinPrimaryContact(saved.id!);
                  }
                }
                if (ctx.mounted) Navigator.pop(ctx);
              },
              style: FilledButton.styleFrom(minimumSize: const Size(90, 42)),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<SafeAssistRepository>();
    final hotline = repo.appSettings.mdrrmoHotline;
    final contacts = repo.emergencyContacts;

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Contacts')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showContactDialog(context),
        icon: const Icon(Icons.person_add),
        label: const Text('Add Contact'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
        children: [
          SectionCard(
            color: AppColors.primaryBlueLight,
            borderColor: const Color(0xFFBFDBFE),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MDRRMO Maramag (Primary Hotline)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryBlueDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hotline,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Source: MDRRMO Maramag Official Advisory (Sept 29, 2026)',
                  style:
                      TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () async {
                          final res =
                              await CommunicationService.openDialer(hotline);
                          if (context.mounted) showActionSnackBar(context, res);
                        },
                        style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 46)),
                        icon: const Icon(Icons.call, size: 18),
                        label: const Text('Call'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          final res = await CommunicationService.openSmsApp(
                              [hotline], '');
                          if (context.mounted) showActionSnackBar(context, res);
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 46),
                          backgroundColor: AppColors.surfaceWhite,
                        ),
                        icon: const Icon(Icons.sms, size: 18),
                        label: const Text('SMS'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MDRRMO Official Facebook / Messenger',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Recommended fallback when cellular voice/SMS signal fails. Copy your prepared summary first, then paste in Messenger.',
                  style:
                      TextStyle(fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    final res = await CommunicationService.copyToClipboard(
                        'Mdrrmo Maramag');
                    if (context.mounted) {
                      showActionSnackBar(
                        context,
                        res,
                        successMessage:
                            'Copied "Mdrrmo Maramag" to search in Facebook Messenger.',
                      );
                    }
                  },
                  style:
                      OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
                  icon: const Icon(Icons.copy, size: 18),
                  label: const Text('Copy Page Name ("Mdrrmo Maramag")'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Trusted Contacts (Family / BHW / Neighbor)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (contacts.isEmpty)
            const SectionCard(
              child: Text(
                'No trusted contacts added yet. Tap "Add Contact" below to save family members or your Barangay Health Worker.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ...contacts.map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.name,
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '${c.relationshipOrRole} • ${c.phoneNumber}',
                                  style: const TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          if (c.isPrimary)
                            const Chip(
                              label: Text('Primary',
                                  style: TextStyle(fontSize: 11)),
                            ),
                          PopupMenuButton<String>(
                            onSelected: (action) async {
                              if (action == 'edit') {
                                await _showContactDialog(context, existing: c);
                              } else if (action == 'primary' && c.id != null) {
                                await repo.pinPrimaryContact(c.id!);
                              } else if (action == 'delete') {
                                await repo.deleteContact(c);
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(
                                  value: 'edit', child: Text('Edit')),
                              if (!c.isPrimary)
                                const PopupMenuItem(
                                    value: 'primary',
                                    child: Text('Set as Primary')),
                              const PopupMenuItem(
                                  value: 'delete', child: Text('Delete')),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final res =
                                    await CommunicationService.openDialer(
                                        c.phoneNumber);
                                if (context.mounted) {
                                  showActionSnackBar(context, res);
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 42)),
                              icon: const Icon(Icons.call, size: 16),
                              label: const Text('Call'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final res =
                                    await CommunicationService.openSmsApp(
                                        [c.phoneNumber], '');
                                if (context.mounted) {
                                  showActionSnackBar(context, res);
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 42)),
                              icon: const Icon(Icons.sms, size: 16),
                              label: const Text('SMS'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}