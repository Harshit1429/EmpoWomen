import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:empower/core/theme/app_theme.dart';
import 'package:empower/presentation/controllers/incident_controller.dart';
import 'package:empower/data/models/incident_model.dart';

class ReportIncidentScreen extends StatefulWidget {
  const ReportIncidentScreen({super.key});

  @override
  State<ReportIncidentScreen> createState() => _ReportIncidentScreenState();
}

class _ReportIncidentScreenState extends State<ReportIncidentScreen> {
  IncidentCategory _category = IncidentCategory.suspiciousActivity;
  final _descriptionController = TextEditingController();
  bool _isAnonymous = true;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<IncidentController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Report an Unsafe Area')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Category', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: IncidentCategory.values.map((c) {
                return ChoiceChip(
                  label: Text(c.name),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'What happened? (optional details help others)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              value: _isAnonymous,
              onChanged: (v) => setState(() => _isAnonymous = v),
              title: const Text('Report anonymously'),
              contentPadding: EdgeInsets.zero,
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await controller.reportIncident(
                    category: _category,
                    description: _descriptionController.text.trim(),
                    isAnonymous: _isAnonymous,
                  );
                  Get.back();
                  Get.snackbar('Thank you', 'Your report helps keep others safe.');
                },
                child: const Text('Submit Report'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
