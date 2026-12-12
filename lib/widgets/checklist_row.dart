import 'package:flutter/material.dart';

import 'record_text.dart';

class ChecklistRow extends StatelessWidget {
  const ChecklistRow({
    super.key,
    required this.title,
    required this.checked,
    this.onTap,
  });

  final String title;
  final bool checked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final green = theme.brightness == Brightness.dark
        ? const Color(0xff4ade80)
        : const Color(0xff15803d);
    return Semantics(
      checked: checked,
      enabled: onTap != null,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Icon(
                checked ? Icons.task_alt : Icons.close,
                size: 22,
                color: checked ? green : colors.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: RecordText(
                    title,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: checked
                          ? colors.onSurface
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
