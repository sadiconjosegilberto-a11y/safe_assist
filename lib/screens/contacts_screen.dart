import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/emergency_contact.dart';
import '../repository/safe_assist_repository.dart';
import '../services/communication_service.dart';
import '../theme/app_colors.dart';
import '../widgets/common_widgets.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  Future<void> _showContactDialog(
    BuildContext context, {
    EmergencyContact? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final roleCtrl =
        TextEditingController(text: existing?.relationshipOrRole ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phoneNumber ?? '');
    bool isPrimary = existing?.isPrimary ?? false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Add Contact' : 'Edit Contact'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(labelText: 'Name *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: roleCtrl,
                  style: const TextStyle(fontSize: 18),
                  decoration: const InputDecoration(
                    labelText: 'Relation (e.g. Family, BHW)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(fontSize: 18),
                  decoration:
                      const InputDecoration(labelText: 'Phone Number *'),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Primary SOS Contact',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                  value: isPrimary,
                  onChanged: (val) => setState(() => isPrimary = val),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              style: TextButton.styleFrom(minimumSize: const Size(90, 50)),
              child: const Text('Cancel', style: TextStyle(fontSize: 17)),
            ),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty ||
                    phoneCtrl.text.trim().isEmpty) {
                  showActionSnackBar(
                    context,
                    const ActionError('Enter both Name and Phone Number.'),
                  );
                  return;
                }
                try {
                  final repo = context.read<SafeAssistRepository>();
                  await repo.addOrUpdateContact(
                    EmergencyContact(
                      id: existing?.id,
                      name: nameCtrl.text.trim(),
                      relationshipOrRole: roleCtrl.text.trim().isEmpty
                          ? 'Family / Trusted'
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
                } catch (_) {
                  if (context.mounted) {
                    showActionSnackBar(
                      context,
                      const ActionError(
                        'Could not save contact on this device. Check available storage.',
                      ),
                    );
                  }
                }
              },
              style: FilledButton.styleFrom(minimumSize: const Size(110, 52)),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final repo = context.watch<SafeAssistRepository>();
    final hotline = repo.appSettings.mdrrmoHotline;
    final contacts = repo.emergencyContacts;

    return Scaffold(
      appBar: AppBar(title: const Text('Contacts')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
        children: [
          SectionCard(
            color: p.primarySoftBg,
            borderColor: p.primarySoftBorder,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MDRRMO Maramag',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: p.primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  hotline,
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () async {
                          HapticFeedback.selectionClick();
                          final res =
                              await CommunicationService.openDialer(hotline);
                          if (context.mounted) showActionSnackBar(context, res);
                        },
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 56),
                        ),
                        icon: const Icon(Icons.call_rounded, size: 22),
                        label: const Text('Call'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          HapticFeedback.selectionClick();
                          final res = await CommunicationService.openSmsApp(
                            [hotline],
                            '',
                          );
                          if (context.mounted) showActionSnackBar(context, res);
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 56),
                        ),
                        icon: const Icon(Icons.sms_rounded, size: 22),
                        label: const Text('Text'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () async {
                    HapticFeedback.selectionClick();
                    final res =
                        await CommunicationService.openMdrrmoMessenger();
                    if (context.mounted) {
                      showActionSnackBar(
                        context,
                        res,
                        successMessage: 'Opening MDRRMO Maramag...',
                      );
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 54),
                  ),
                  icon: const Icon(Icons.chat_bubble_rounded, size: 22),
                  label: const Text('Open MDRRMO Messenger'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Trusted Contacts',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: () => _showContactDialog(context),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(124, 52),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                icon: const Icon(Icons.person_add_rounded, size: 22),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (contacts.isEmpty)
            SectionCard(
              child: Text(
                'No contacts added yet. Tap Add to save family or your BHW.',
                style: TextStyle(fontSize: 17, color: p.textSecondary),
              ),
            )
          else
            ...contacts.map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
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
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        c.name,
                                        style: TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w800,
                                          color: p.textPrimary,
                                        ),
                                      ),
                                    ),
                                    if (c.isPrimary) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: p.primarySoftBg,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color: p.primarySoftBorder,
                                          ),
                                        ),
                                        child: Text(
                                          'Primary',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w800,
                                            color: p.primaryDark,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${c.relationshipOrRole} • ${c.phoneNumber}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: p.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!c.isPrimary && c.id != null)
                            IconButton(
                              tooltip: 'Set Primary',
                              iconSize: 26,
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              onPressed: () async {
                                try {
                                  await repo.pinPrimaryContact(c.id!);
                                } catch (_) {
                                  if (context.mounted) {
                                    showActionSnackBar(
                                      context,
                                      const ActionError(
                                        'Could not update primary contact.',
                                      ),
                                    );
                                  }
                                }
                              },
                              icon: Icon(
                                Icons.star_outline_rounded,
                                color: p.textSecondary,
                              ),
                            ),
                          IconButton(
                            tooltip: 'Edit',
                            iconSize: 26,
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            onPressed: () =>
                                _showContactDialog(context, existing: c),
                            icon: Icon(Icons.edit_rounded, color: p.textPrimary),
                          ),
                          IconButton(
                            tooltip: 'Delete',
                            iconSize: 26,
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              minHeight: 48,
                            ),
                            onPressed: () async {
                              try {
                                await repo.deleteContact(c);
                              } catch (_) {
                                if (context.mounted) {
                                  showActionSnackBar(
                                    context,
                                    const ActionError(
                                      'Could not delete contact on this device.',
                                    ),
                                  );
                                }
                              }
                            },
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              color: p.sosBannerText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final res =
                                    await CommunicationService.openDialer(
                                  c.phoneNumber,
                                );
                                if (context.mounted) {
                                  showActionSnackBar(context, res);
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 54),
                              ),
                              icon: const Icon(Icons.call_rounded, size: 20),
                              label: const Text('Call'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                final res =
                                    await CommunicationService.openSmsApp(
                                  [c.phoneNumber],
                                  '',
                                );
                                if (context.mounted) {
                                  showActionSnackBar(context, res);
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 54),
                              ),
                              icon: const Icon(Icons.sms_rounded, size: 20),
                              label: const Text('Text'),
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