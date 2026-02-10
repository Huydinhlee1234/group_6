import 'package:flutter/material.dart';
import '../../../../../models/campaign.dart';

class ReportFilterCard extends StatelessWidget {
  final List<Campaign> campaigns;
  final List<String> classes;
  final int selectedCampaignId;
  final String selectedClass;
  final Function(int?) onCampaignChanged;
  final Function(String?) onClassChanged;

  const ReportFilterCard({
    super.key,
    required this.campaigns,
    required this.classes,
    required this.selectedCampaignId,
    required this.selectedClass,
    required this.onCampaignChanged,
    required this.onClassChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Chọn Chiến dịch
            DropdownButtonFormField<int>(
              value: selectedCampaignId,
              decoration: const InputDecoration(labelText: 'Chiến dịch', border: OutlineInputBorder()),
              items: campaigns.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
              onChanged: onCampaignChanged,
            ),
            const SizedBox(height: 16),
            // Chọn Lớp
            DropdownButtonFormField<String>(
              value: selectedClass,
              decoration: const InputDecoration(labelText: 'Lớp', border: OutlineInputBorder()),
              items: [
                const DropdownMenuItem(value: 'all', child: Text('Tất cả lớp')),
                ...classes.map((c) => DropdownMenuItem(value: c, child: Text(c))),
              ],
              onChanged: onClassChanged,
            ),
          ],
        ),
      ),
    );
  }
}