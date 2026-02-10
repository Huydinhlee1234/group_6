// lib/ui/widgets/role_option_card.dart
import 'package:flutter/material.dart';

class RoleOptionCard extends StatelessWidget {
  final bool isSelected;
  final String label;
  final String subLabel;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const RoleOptionCard({
    super.key,
    required this.isSelected,
    required this.label,
    required this.subLabel,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.05) : Colors.transparent,
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade300,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            // Radio Circle Indicator
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                    color: isSelected ? color : Colors.grey.shade400,
                    width: 2
                ),
              ),
              child: isSelected
                  ? Center(
                  child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle)
                  )
              )
                  : null,
            ),
            const SizedBox(width: 12),

            // Icon Circle
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected ? color : Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: Icon(
                  icon,
                  size: 20,
                  color: isSelected ? Colors.white : Colors.grey
              ),
            ),
            const SizedBox(width: 12),

            // Text Info
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
                Text(subLabel, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            )
          ],
        ),
      ),
    );
  }
}