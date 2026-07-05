import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:empower/core/theme/app_theme.dart';
import 'package:empower/presentation/controllers/contacts_controller.dart';
import 'package:empower/presentation/widgets/emergency_contact_tile.dart';
import 'package:empower/presentation/screens/home/home_screen.dart';

class ContactsScreen extends StatelessWidget {
  final bool isOnboarding;
  const ContactsScreen({super.key, this.isOnboarding = false});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ContactsController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Trusted Contacts')),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'pick_from_phone',
            onPressed: () => _pickFromPhoneContacts(context, controller),
            icon: const Icon(Icons.contacts),
            label: const Text('From Phone'),
            backgroundColor: AppColors.secondary,
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'add_manual',
            onPressed: () => _showAddContactSheet(context, controller),
            icon: const Icon(Icons.person_add),
            label: const Text('Add Contact'),
          ),
        ],
      ),
      body: Column(
        children: [
          if (isOnboarding)
            Container(
              width: double.infinity,
              color: AppColors.primary.withOpacity(0.08),
              padding: const EdgeInsets.all(16),
              child: const Text(
                'Add at least 2 people you trust. They will be notified with your live location the moment you trigger an SOS.',
                style: TextStyle(fontSize: 13),
              ),
            ),
          Expanded(
            child: Obx(() {
              if (controller.contacts.isEmpty) {
                return const Center(child: Text('No trusted contacts yet.\nTap "Add Contact" to get started.', textAlign: TextAlign.center));
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 12),
                itemCount: controller.contacts.length,
                itemBuilder: (context, index) {
                  final contact = controller.contacts[index];
                  return EmergencyContactTile(
                    contact: contact,
                    onCall: () {},
                    onEdit: () => _showAddContactSheet(context, controller, existing: contact),
                    onDelete: () => controller.removeContact(contact.id),
                  );
                },
              );
            }),
          ),
          if (isOnboarding)
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: Obx(() => ElevatedButton(
                      onPressed: controller.hasEnoughContacts ? () => Get.offAll(() => const HomeScreen()) : null,
                      child: Text(controller.hasEnoughContacts ? 'Continue to App' : 'Add at least 2 contacts'),
                    )),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _pickFromPhoneContacts(BuildContext context, ContactsController controller) async {
    final granted = await FlutterContacts.requestPermission();
    if (!granted) {
      Get.snackbar('Permission needed', 'Allow contacts access to import a trusted contact.');
      return;
    }
    final contact = await FlutterContacts.openExternalPick();
    if (contact == null) return;
    final full = await FlutterContacts.getContact(contact.id);
    final phone = full?.phones.isNotEmpty == true ? full!.phones.first.number : null;
    if (phone == null) {
      Get.snackbar('No phone number', 'That contact has no phone number saved.');
      return;
    }
    await controller.addContact(name: full!.displayName, phone: phone, relation: 'Other');
    Get.snackbar('Contact added', '${full.displayName} added as a trusted contact.');
  }

  void _showAddContactSheet(BuildContext context, ContactsController controller, {dynamic existing}) {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final phoneController = TextEditingController(text: existing?.phone ?? '');
    String relation = existing?.relation ?? 'Family';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 20, right: 20, top: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(existing == null ? 'Add Trusted Contact' : 'Edit Contact', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
              const SizedBox(height: 12),
              TextField(controller: phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Phone Number')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: relation,
                decoration: const InputDecoration(labelText: 'Relation'),
                items: ['Family', 'Friend', 'Colleague', 'Neighbor', 'Other']
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (v) => relation = v ?? relation,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (nameController.text.trim().isEmpty || phoneController.text.trim().isEmpty) return;
                    controller.addContact(name: nameController.text.trim(), phone: phoneController.text.trim(), relation: relation);
                    Navigator.pop(context);
                  },
                  child: const Text('Save Contact'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
