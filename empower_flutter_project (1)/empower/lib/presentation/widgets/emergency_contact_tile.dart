import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:empower/core/theme/app_theme.dart';
import 'package:empower/data/models/trusted_contact_model.dart';

class EmergencyContactTile extends StatelessWidget {
  final TrustedContactModel contact;
  final VoidCallback onCall;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const EmergencyContactTile({
    super.key,
    required this.contact,
    required this.onCall,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Slidable(
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(onPressed: (_) => onEdit(), backgroundColor: AppColors.warningAmber, icon: Icons.edit, label: 'Edit'),
          SlidableAction(onPressed: (_) => onDelete(), backgroundColor: AppColors.sosRed, icon: Icons.delete, label: 'Delete'),
        ],
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
        child: ListTile(
          leading: CircleAvatar(backgroundColor: AppColors.primary.withOpacity(0.15), child: Text(contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold))),
          title: Text(contact.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('${contact.relation} • ${contact.phone}'),
          trailing: IconButton(icon: const Icon(Icons.call, color: AppColors.safeGreen), onPressed: onCall),
        ),
      ),
    );
  }
}
