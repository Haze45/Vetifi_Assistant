import 'package:flutter/material.dart';

import '../../data/models/case_details_model.dart';

class CaseDetailsCard extends StatelessWidget {
  final CaseDetailsModel details;
  final ValueChanged<String> onMissingItemTap;

  const CaseDetailsCard({
    super.key,
    required this.details,
    required this.onMissingItemTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.assignment_rounded, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Case Details',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),

            const SizedBox(height: 16),

            _buildDetailRow('Species', details.species),
            _buildDetailRow('Age', details.age),
            _buildDetailRow('Duration', details.duration),

            const SizedBox(height: 12),

            Text(
              'Reported signs',
              style: Theme.of(context).textTheme.titleSmall,
            ),

            const SizedBox(height: 8),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: details.signs.map((sign) {
                return Chip(
                  avatar: const Icon(Icons.info_outline, size: 16),
                  label: Text(sign),
                );
              }).toList(),
            ),

            if (details.missing.isNotEmpty) ...[
              const SizedBox(height: 16),

              Text(
                'Additional information needed',
                style: Theme.of(context).textTheme.titleSmall,
              ),

              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: details.missing.map((item) {
                  return ActionChip(
                    avatar: const Icon(Icons.add_circle_outline, size: 16),
                    label: Text(item),
                    onPressed: () => onMissingItemTap(item),
                  );
                }).toList(),
              ),

              const SizedBox(height: 4),

              Text(
                'Tap an item to provide the missing information.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
